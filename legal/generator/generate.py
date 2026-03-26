#!/usr/bin/env python3
"""Legal document generator - Termly-style wizard-based clause assembly."""

from __future__ import annotations

import argparse
import html
import json
import logging
import re
import sys
from datetime import date
from pathlib import Path
from typing import Any

logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s")
log = logging.getLogger(__name__)

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------

GENERATOR_DIR = Path(__file__).resolve().parent
CLAUSES_DIR = GENERATOR_DIR / "clauses"
WIZARD_MAPS_DIR = GENERATOR_DIR / "wizard-maps"
DEFAULT_CONFIG = GENERATOR_DIR / "config.json"
DEFAULT_OUTPUT_DIR = GENERATOR_DIR / "output"

DOC_TYPES = [
    "privacy-policy",
    "terms-of-service",
    "eula",
    "cookie-policy",
    "disclaimer",
    "acceptable-use",
]

# Map from config key (underscore) to directory name (hyphen)
DOC_KEY_TO_DIR: dict[str, str] = {
    "privacy_policy": "privacy-policy",
    "terms_of_service": "terms-of-service",
    "eula": "eula",
    "cookie_policy": "cookie-policy",
    "disclaimer": "disclaimer",
    "acceptable_use": "acceptable-use",
}

DIR_TO_DOC_KEY: dict[str, str] = {v: k for k, v in DOC_KEY_TO_DIR.items()}

# Human-readable labels for personal_info items
PERSONAL_INFO_LABELS: dict[str, str] = {
    "names": "Names",
    "emails": "Email addresses",
    "phones": "Phone numbers",
    "addresses": "Mailing addresses",
    "usernames": "Usernames",
    "passwords": "Passwords",
    "contact_preferences": "Contact preferences",
    "billing_addresses": "Billing addresses",
    "debit_credit_numbers": "Debit/credit card numbers",
    "auth_data": "Authentication data",
}

# Human-readable labels for CCPA categories
CCPA_CATEGORY_LABELS: dict[str, str] = {
    "identifiers": "Identifiers (e.g., real name, alias, postal address, unique personal identifier, online identifier, IP address, email address, account name, SSN, driver's license number, passport number, or other similar identifiers)",
    "personal_info_ca": "Personal information as defined in the California Customer Records statute (e.g., name, contact information, education, employment, employment history, and financial information)",
    "protected_characteristics": "Characteristics of protected classifications under California or federal law (e.g., gender, age, date of birth, race and ethnicity, national origin, marital status, or other demographic data)",
    "commercial_info": "Commercial information (e.g., records of products or services purchased, obtained, or considered, or other purchasing or consuming histories or tendencies)",
    "biometric": "Biometric information (e.g., fingerprints, faceprints, and voiceprints)",
    "internet_activity": "Internet or other similar network activity (e.g., browsing history, search history, online behavior, interest data, and interactions with our and other websites, applications, systems, and advertisements)",
    "geolocation_data": "Geolocation data (e.g., device location)",
    "audio_visual": "Audio, electronic, visual, thermal, olfactory, or similar information (e.g., images and audio, video, or call recordings)",
    "employment_info": "Professional or employment-related information (e.g., business contact details, job title, work history and professional qualifications)",
    "education_info": "Education information (e.g., student records and directory information)",
    "inferences": "Inferences drawn from any of the collected personal information (e.g., creating a profile about a consumer reflecting the consumer's preferences, characteristics, psychological trends, predispositions, behavior, attitudes, intelligence, abilities, and aptitudes)",
}

# Human-readable labels for payment methods
PAYMENT_METHOD_LABELS: dict[str, str] = {
    "visa": "Visa",
    "mastercard": "Mastercard",
    "amex": "American Express",
    "discover": "Discover",
    "paypal": "PayPal",
}

# Human-readable labels for license restrictions
LICENSE_RESTRICTION_LABELS: dict[str, str] = {
    "modify": "Modify, alter, or make changes to the Application",
    "distribute": "Distribute, publish, or make available the Application to third parties",
    "reverse_engineer": "Reverse engineer, disassemble, decompile, or decode the Application",
    "sublicense": "Sublicense, lease, rent, or lend the Application to any third party",
    "create_derivatives": "Create derivative works based on the Application",
    "sell": "Sell, resell, or commercially exploit the Application",
    "publicly_display": "Publicly display or publicly perform the Application",
}


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------


def load_json(path: Path) -> dict[str, Any]:
    """Load and parse a JSON file."""
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def flatten_config(company: dict[str, Any], doc_config: dict[str, Any], root_config: dict[str, Any]) -> dict[str, str]:
    """Build a flat variable map for template replacement.

    Merges company-level, document-level, and root-level config values.
    Nested keys like company.name become company_name.  Direct doc-level
    keys are available as-is.
    """
    variables: dict[str, str] = {}

    # Root-level keys (e.g., date)
    for k, v in root_config.items():
        if isinstance(v, str):
            variables[k] = v

    # Company fields (prefixed and unprefixed)
    for k, v in company.items():
        if isinstance(v, str):
            variables[f"company_{k}"] = v
            variables[k] = v

    # Document-level overrides
    for k, v in doc_config.items():
        if isinstance(v, str):
            variables[k] = v

    # Convenience aliases
    variables.setdefault("last_updated", root_config.get("date", date.today().isoformat()))
    variables.setdefault("last_updated_date", variables.get("last_updated", date.today().isoformat()))
    variables.setdefault("company_name", company.get("name", ""))
    variables.setdefault("contact_email", company.get("contact_email", company.get("email", "")))
    variables.setdefault("website_url", company.get("website_url", ""))
    variables.setdefault("payment_processor", company.get("payment_processor", ""))

    # Parse city and zip from company address (format: "339 Market St, Saddle Brook, NJ 07663")
    address = company.get("address", "")
    if address and "company_city" not in variables:
        parts = [p.strip() for p in address.split(",")]
        if len(parts) >= 2:
            variables.setdefault("company_city", parts[-2] if len(parts) >= 3 else parts[-1])
        if len(parts) >= 1:
            # Last part often has "STATE ZIP"
            last_part = parts[-1].strip()
            zip_match = re.search(r"(\d{5}(?:-\d{4})?)", last_part)
            if zip_match:
                variables.setdefault("company_zip", zip_match.group(1))

    # Governing law defaults from company location
    variables.setdefault("governing_law_state", company.get("state", ""))
    variables.setdefault("governing_law_county", company.get("county", ""))
    variables.setdefault("governing_law_country", company.get("country", "United States"))

    # Privacy/contact aliases
    variables.setdefault("privacy_email_address", company.get("email", variables.get("contact_email", "")))

    # Payment processor privacy URL
    processor = variables.get("payment_processor", "").lower()
    if "stripe" in processor or not processor:
        pp_url = "https://stripe.com/privacy"
    else:
        pp_url = ""
    variables.setdefault("payment_processor_privacy_url", pp_url)
    variables.setdefault("payment_processor_url", pp_url)

    # Product description text — when used as a template variable, resolve to the text
    pdt = doc_config.get("product_description_text", "")
    variables.setdefault("product_description_text", pdt)
    if pdt:
        variables["product_description"] = pdt

    # Server/transfer locations
    variables.setdefault("server_locations", "United States")
    variables.setdefault("transfer_countries", "United States")

    # DSAR portal URL
    website = variables.get("website_url", "")
    if website:
        variables.setdefault("dsar_portal_url", website.rstrip("/") + "/dsar")
    else:
        variables.setdefault("dsar_portal_url", variables.get("contact_email", ""))

    return variables


def to_bool(value: Any) -> bool:
    """Coerce a value to boolean."""
    if isinstance(value, bool):
        return value
    if isinstance(value, str):
        return value.lower() in ("true", "yes", "1")
    return bool(value)


# ---------------------------------------------------------------------------
# Clause resolution
# ---------------------------------------------------------------------------


def resolve_clauses(
    wizard_map: dict[str, Any],
    doc_config: dict[str, Any],
) -> list[str]:
    """Determine which clauses are active based on wizard map and config answers.

    Returns a de-duplicated list of clause names in clause_order.
    """
    active: set[str] = set()
    questions = wizard_map.get("questions", [])
    base_clauses = wizard_map.get("base_clauses", [])
    clause_order: list[str] = wizard_map.get("clause_order", [])

    # Always include base clauses
    active.update(base_clauses)

    for question in questions:
        qid: str = question["id"]
        qtype: str = question.get("type", "boolean")
        answer = doc_config.get(qid)

        if answer is None:
            continue

        # Check conditional visibility (show_if)
        show_if = question.get("show_if")
        if show_if:
            visible = True
            for dep_key, dep_val in show_if.items():
                actual = doc_config.get(dep_key)
                if isinstance(dep_val, bool):
                    if to_bool(actual) != dep_val:
                        visible = False
                        break
                elif str(actual) != str(dep_val):
                    visible = False
                    break
            if not visible:
                continue

        # --- Standard wizard map format (clauses dict on question) ---
        clauses_map = question.get("clauses", {})

        if qtype in ("boolean", "yes_no"):
            bool_val = to_bool(answer)
            key = "true" if bool_val else "false"
            clause_list = clauses_map.get(key, [])
            active.update(clause_list)

            # Disclaimer / acceptable-use alternate format: adds_clauses
            if bool_val:
                adds = question.get("adds_clauses", [])
                active.update(adds)

        elif qtype == "select":
            str_val = str(answer)
            clause_list = clauses_map.get(str_val, [])
            active.update(clause_list)

            # Handle _any key
            if str_val and "_any" in clauses_map:
                active.update(clauses_map["_any"])

        elif qtype == "multi_select":
            items = answer if isinstance(answer, list) else [answer]
            for item in items:
                clause_list = clauses_map.get(str(item), [])
                active.update(clause_list)
            # Handle _any key if any item selected
            if items and "_any" in clauses_map:
                active.update(clauses_map["_any"])

        elif qtype == "array":
            # For array types (e.g., specific_cookies), check _non_empty
            if isinstance(answer, list) and len(answer) > 0:
                if "_non_empty" in clauses_map:
                    active.update(clauses_map["_non_empty"])

        elif qtype == "text":
            str_val = str(answer).strip()
            if str_val and "_any" in clauses_map:
                active.update(clauses_map["_any"])

    # Sort by clause_order, keeping only active ones
    ordered: list[str] = []
    for clause_name in clause_order:
        if clause_name in active:
            ordered.append(clause_name)

    # Add any active clauses not in clause_order at the end
    for clause_name in sorted(active):
        if clause_name not in ordered:
            ordered.append(clause_name)

    return ordered


# ---------------------------------------------------------------------------
# Dynamic content builders
# ---------------------------------------------------------------------------


def build_personal_info_list(doc_config: dict[str, Any]) -> str:
    """Build an HTML bullet list of collected personal info types."""
    items = doc_config.get("personal_info", [])
    if not items:
        return ""
    lines = ["<ul>"]
    for item in items:
        label = PERSONAL_INFO_LABELS.get(item, item.replace("_", " ").title())
        lines.append(f"  <li>{html.escape(label)}</li>")
    lines.append("</ul>")
    return "\n".join(lines)


def build_ccpa_table(doc_config: dict[str, Any]) -> str:
    """Build an HTML table of CCPA data categories."""
    categories = doc_config.get("ccpa_categories", {})
    if not categories:
        return ""

    rows = []
    for cat_key, cat_data in categories.items():
        if not isinstance(cat_data, dict):
            continue
        label = CCPA_CATEGORY_LABELS.get(cat_key, cat_key.replace("_", " ").title())
        collected = "YES" if cat_data.get("collected") else "NO"
        disclosed = "YES" if cat_data.get("disclosed") else "NO"
        rows.append(
            f"    <tr>\n"
            f"      <td>{html.escape(label)}</td>\n"
            f"      <td>{collected}</td>\n"
            f"      <td>{disclosed}</td>\n"
            f"    </tr>"
        )

    if not rows:
        return ""

    return (
        '<table class="ccpa-table">\n'
        "  <thead>\n"
        "    <tr>\n"
        "      <th>Category</th>\n"
        "      <th>Collected</th>\n"
        "      <th>Disclosed for Business Purpose</th>\n"
        "    </tr>\n"
        "  </thead>\n"
        "  <tbody>\n"
        + "\n".join(rows)
        + "\n  </tbody>\n"
        "</table>"
    )


def build_payment_methods_list(doc_config: dict[str, Any]) -> str:
    """Build a comma-separated string of accepted payment methods."""
    methods = doc_config.get("payment_methods", [])
    if not methods:
        return ""
    labels = [PAYMENT_METHOD_LABELS.get(m, m.title()) for m in methods]
    return ", ".join(labels)


def build_license_restrictions_list(doc_config: dict[str, Any]) -> str:
    """Build an HTML bullet list of license restrictions."""
    restrictions = doc_config.get("license_restrictions", [])
    if not restrictions:
        return ""
    lines = ["<ul>"]
    for r in restrictions:
        label = LICENSE_RESTRICTION_LABELS.get(r, r.replace("_", " ").title())
        lines.append(f"  <li>{html.escape(label)}</li>")
    lines.append("</ul>")
    return "\n".join(lines)


def build_cookie_table(doc_config: dict[str, Any]) -> str:
    """Build an HTML table of specific cookies."""
    cookies = doc_config.get("specific_cookies", [])
    if not cookies:
        return ""

    rows = []
    for cookie in cookies:
        name = html.escape(str(cookie.get("name", "")))
        provider = html.escape(str(cookie.get("provider", "")))
        purpose = html.escape(str(cookie.get("purpose", "")))
        duration = html.escape(str(cookie.get("duration", "")))
        rows.append(
            f"    <tr>\n"
            f"      <td>{name}</td>\n"
            f"      <td>{provider}</td>\n"
            f"      <td>{purpose}</td>\n"
            f"      <td>{duration}</td>\n"
            f"    </tr>"
        )

    return (
        '<table class="cookie-table">\n'
        "  <thead>\n"
        "    <tr>\n"
        "      <th>Cookie Name</th>\n"
        "      <th>Provider</th>\n"
        "      <th>Purpose</th>\n"
        "      <th>Duration</th>\n"
        "    </tr>\n"
        "  </thead>\n"
        "  <tbody>\n"
        + "\n".join(rows)
        + "\n  </tbody>\n"
        "</table>"
    )


# ---------------------------------------------------------------------------
# Template processing
# ---------------------------------------------------------------------------


def process_simple_handlebars(content: str, variables: dict[str, str], doc_config: dict[str, Any]) -> str:
    """Process simple Handlebars-like constructs in clause HTML.

    Handles:
    - {{variable}} replacement
    - {{#if key}}...{{/if}} conditional blocks
    - {{#each key}}...{{/each}} iteration blocks
    - {{this}} inside each blocks
    """
    # Process {{#if key}}...{{/if}} blocks
    if_pattern = re.compile(r"\{\{#if\s+(\w+)\}\}(.*?)\{\{/if\}\}", re.DOTALL)

    def replace_if(match: re.Match) -> str:
        key = match.group(1)
        body = match.group(2)
        val = doc_config.get(key) or variables.get(key)
        if val and to_bool(val):
            return body
        return ""

    content = if_pattern.sub(replace_if, content)

    # Process {{#each key}}...{{/each}} blocks
    each_pattern = re.compile(r"\{\{#each\s+(\w+)\}\}(.*?)\{\{/each\}\}", re.DOTALL)

    def replace_each(match: re.Match) -> str:
        key = match.group(1)
        body = match.group(2)
        items = doc_config.get(key)
        if not isinstance(items, list):
            return ""
        result = []
        for item in items:
            if isinstance(item, str):
                result.append(body.replace("{{this}}", html.escape(item)))
            elif isinstance(item, dict):
                rendered = body
                for k, v in item.items():
                    rendered = rendered.replace(f"{{{{this.{k}}}}}", html.escape(str(v)))
                    rendered = rendered.replace(f"{{{{{k}}}}}", html.escape(str(v)))
                result.append(rendered)
        return "".join(result)

    content = each_pattern.sub(replace_each, content)

    # Replace special dynamic content markers
    content = content.replace("{{personal_info_list}}", build_personal_info_list(doc_config))
    content = content.replace("{{ccpa_table}}", build_ccpa_table(doc_config))
    content = content.replace("{{payment_methods_list}}", build_payment_methods_list(doc_config))
    content = content.replace("{{license_restrictions_list}}", build_license_restrictions_list(doc_config))
    content = content.replace("{{cookie_table}}", build_cookie_table(doc_config))

    # Replace {{#each personal_info_items}} with the built list items
    personal_items = doc_config.get("personal_info", [])
    items_pattern = re.compile(
        r"\{\{#each personal_info_items\}\}(.*?)\{\{/each\}\}", re.DOTALL
    )
    if personal_items and items_pattern.search(content):
        def replace_items(match: re.Match) -> str:
            body = match.group(1)
            result = []
            for item in personal_items:
                label = PERSONAL_INFO_LABELS.get(item, item.replace("_", " ").title())
                result.append(body.replace("{{this}}", html.escape(label)))
            return "".join(result)
        content = items_pattern.sub(replace_items, content)

    # Replace {{variable}} placeholders
    def replace_var(match: re.Match) -> str:
        key = match.group(1).strip()
        return variables.get(key, match.group(0))

    content = re.sub(r"\{\{(\w+)\}\}", replace_var, content)

    return content


def add_section_numbers(assembled_html: str) -> str:
    """Auto-number <h2> headings as sections (1, 2, 3...).

    Also collects headings for the table of contents.
    """
    counter = 0
    toc_entries: list[tuple[str, str]] = []

    def number_h2(match: re.Match) -> str:
        nonlocal counter
        counter += 1
        # Extract any attributes on the h2
        attrs = match.group(1) or ""
        heading_text = match.group(2)
        anchor = f"section-{counter}"
        toc_entries.append((anchor, heading_text))
        return f'<h2{attrs} id="{anchor}"><span class="section-number">{counter}.</span> {heading_text}</h2>'

    # Match <h2> or <h2 class="..."> etc.
    numbered = re.sub(r"<h2([^>]*)>(.*?)</h2>", number_h2, assembled_html)

    # Build table of contents
    if toc_entries:
        toc_lines = ['<nav class="table-of-contents">', "<h2>Table of Contents</h2>", "<ol>"]
        for anchor, text in toc_entries:
            # Strip HTML tags from heading text for TOC
            clean_text = re.sub(r"<[^>]+>", "", text)
            toc_lines.append(f'  <li><a href="#{anchor}">{clean_text}</a></li>')
        toc_lines.extend(["</ol>", "</nav>", "<hr>"])
        toc_html = "\n".join(toc_lines)

        # Insert TOC after the first </p> or after <h1>...</h1>...<p>...</p>
        # Find a good insertion point: after the intro paragraph(s) before first <h2>
        first_h2 = numbered.find("<h2")
        if first_h2 > 0:
            numbered = numbered[:first_h2] + toc_html + "\n" + numbered[first_h2:]
        else:
            numbered = toc_html + "\n" + numbered

    return numbered


def wrap_html(title: str, body: str, css_path: str = "styles.css") -> str:
    """Wrap assembled clause HTML in a full HTML page."""
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>{html.escape(title)}</title>
  <link rel="stylesheet" href="{html.escape(css_path)}">
</head>
<body>
  <main class="legal-document">
{body}
  </main>
  <footer class="legal-footer">
    <p>Generated by PandyClaw Legal Document Generator</p>
  </footer>
</body>
</html>"""


# ---------------------------------------------------------------------------
# Document generation
# ---------------------------------------------------------------------------


def generate_document(
    doc_key: str,
    doc_config: dict[str, Any],
    company: dict[str, Any],
    root_config: dict[str, Any],
    output_dir: Path,
    *,
    dry_run: bool = False,
) -> Path | None:
    """Generate a single legal document.

    Args:
        doc_key: Config key like 'privacy_policy'.
        doc_config: The document-specific config dict.
        company: Company-level config dict.
        root_config: The full root config.
        output_dir: Where to write the HTML file.
        dry_run: If True, just log clauses without writing.

    Returns:
        Path to the generated file, or None on dry run.
    """
    dir_name = DOC_KEY_TO_DIR.get(doc_key, doc_key.replace("_", "-"))
    wizard_map_path = WIZARD_MAPS_DIR / f"{dir_name}.json"

    if not wizard_map_path.exists():
        log.error("Wizard map not found: %s", wizard_map_path)
        return None

    wizard_map = load_json(wizard_map_path)
    clauses_dir = CLAUSES_DIR / dir_name

    # Resolve which clauses are active
    active_clauses = resolve_clauses(wizard_map, doc_config)

    log.info("Document: %s", dir_name)
    log.info("  Active clauses (%d): %s", len(active_clauses), ", ".join(active_clauses))

    if dry_run:
        log.info("  [DRY RUN] Would generate %s/%s.html", output_dir, dir_name)
        return None

    # Build variable map
    variables = flatten_config(company, doc_config, root_config)

    # Determine document title
    title = doc_config.get("policy_title") or doc_config.get("document_title") or wizard_map.get("title_default", dir_name.replace("-", " ").title())
    # Handle select-style document_title (e.g., "terms_of_service" -> "Terms of Service")
    title_map = {
        "terms_of_use": "Terms of Use",
        "terms_of_service": "Terms of Service",
        "terms_and_conditions": "Terms and Conditions",
    }
    if title in title_map:
        title = title_map[title]
    variables["policy_title"] = title
    variables["document_title"] = title

    # Read and assemble clauses
    assembled_parts: list[str] = []
    for clause_name in active_clauses:
        clause_file = clauses_dir / f"{clause_name}.html"
        if not clause_file.exists():
            log.warning("  Clause file missing: %s (skipping)", clause_file)
            continue

        clause_html = clause_file.read_text(encoding="utf-8")
        processed = process_simple_handlebars(clause_html, variables, doc_config)
        assembled_parts.append(processed)

    if not assembled_parts:
        log.warning("  No clause content assembled for %s", dir_name)
        return None

    assembled = "\n\n".join(assembled_parts)

    # Add section numbers and TOC
    assembled = add_section_numbers(assembled)

    # Compute relative CSS path from output dir to styles.css
    try:
        css_rel = Path("../styles.css")
        # If output dir is the default (generator/output), ../styles.css works.
        # Otherwise compute relative path.
        if output_dir != DEFAULT_OUTPUT_DIR:
            css_abs = GENERATOR_DIR / "styles.css"
            try:
                css_rel = css_abs.relative_to(output_dir)
            except ValueError:
                # Different tree; use absolute or best guess
                css_rel = Path("../styles.css")
    except Exception:
        css_rel = Path("../styles.css")

    full_html = wrap_html(title, assembled, str(css_rel))

    # Write output
    output_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_dir / f"{dir_name}.html"
    output_path.write_text(full_html, encoding="utf-8")
    log.info("  Written: %s", output_path)
    return output_path


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    """Parse command-line arguments."""
    parser = argparse.ArgumentParser(
        description="Legal document generator - wizard-based clause assembly.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=(
            "Examples:\n"
            "  python generate.py\n"
            "  python generate.py --config my-config.json\n"
            "  python generate.py --documents privacy-policy,eula\n"
            "  python generate.py --dry-run\n"
        ),
    )
    parser.add_argument(
        "--config",
        type=Path,
        default=DEFAULT_CONFIG,
        help=f"Path to config JSON file (default: {DEFAULT_CONFIG})",
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=DEFAULT_OUTPUT_DIR,
        help=f"Output directory for generated HTML (default: {DEFAULT_OUTPUT_DIR})",
    )
    parser.add_argument(
        "--documents",
        type=str,
        default=None,
        help="Comma-separated list of document types to generate (e.g., privacy-policy,eula). Default: all enabled.",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Show which clauses would be included without generating files.",
    )
    parser.add_argument(
        "--verbose",
        "-v",
        action="store_true",
        help="Enable verbose logging.",
    )
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    """Main entry point."""
    args = parse_args(argv)

    if args.verbose:
        logging.getLogger().setLevel(logging.DEBUG)

    # Load config
    config_path: Path = args.config
    if not config_path.exists():
        log.error("Config file not found: %s", config_path)
        return 1

    config = load_json(config_path)
    company: dict[str, Any] = config.get("company", {})
    documents: dict[str, Any] = config.get("documents", {})

    if not documents:
        log.error("No 'documents' section found in config.")
        return 1

    # Filter to requested document types
    requested: set[str] | None = None
    if args.documents:
        # Accept either hyphenated or underscored names
        raw = [d.strip() for d in args.documents.split(",")]
        requested = set()
        for r in raw:
            # Normalize to underscore key
            key = r.replace("-", "_")
            if key in DOC_KEY_TO_DIR:
                requested.add(key)
            elif r in DIR_TO_DOC_KEY:
                requested.add(DIR_TO_DOC_KEY[r])
            else:
                log.warning("Unknown document type: %s (skipping)", r)

    generated: list[Path] = []
    skipped: list[str] = []

    for doc_key, doc_config in documents.items():
        if not isinstance(doc_config, dict):
            continue

        # Check if enabled
        if not doc_config.get("enabled", False):
            skipped.append(doc_key)
            continue

        # Check if in requested set
        if requested is not None and doc_key not in requested:
            skipped.append(doc_key)
            continue

        result = generate_document(
            doc_key=doc_key,
            doc_config=doc_config,
            company=company,
            root_config=config,
            output_dir=args.output_dir,
            dry_run=args.dry_run,
        )
        if result:
            generated.append(result)

    # Summary
    log.info("---")
    log.info("Generated: %d document(s)", len(generated))
    if skipped:
        log.info("Skipped: %s", ", ".join(skipped))
    if args.dry_run:
        log.info("(Dry run - no files written)")

    return 0


if __name__ == "__main__":
    sys.exit(main())
