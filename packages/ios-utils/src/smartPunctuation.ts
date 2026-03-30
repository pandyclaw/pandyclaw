export function sanitizeSmartPunctuation(str: string): string {
  return str
    .replace(/[\u2018\u2019]/g, "'")   // curly single quotes → straight
    .replace(/[\u201C\u201D]/g, '"')   // curly double quotes → straight
    .replace(/\u2013/g, '-')            // en dash → hyphen
    .replace(/\u2014/g, '--')           // em dash → double hyphen
    .replace(/\u2026/g, '...')          // ellipsis → three dots
    .replace(/\u00B7/g, '.');           // middle dot → period
}
