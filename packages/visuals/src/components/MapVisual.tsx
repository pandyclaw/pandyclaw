"use client";

import { useEffect, useRef } from "react";
import type { MapConfig, VisualComponentProps } from "../types";

export default function MapVisual({
  config,
  interactive = false,
  className,
}: VisualComponentProps<MapConfig>) {
  const containerRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<unknown>(null);

  useEffect(() => {
    if (!containerRef.current || mapRef.current) return;

    let cancelled = false;

    async function initMap() {
      const L = (await import("leaflet")).default;

      if (cancelled || !containerRef.current) return;

      // Fix default icon paths
      delete (L.Icon.Default.prototype as unknown as Record<string, unknown>)._getIconUrl;
      L.Icon.Default.mergeOptions({
        iconRetinaUrl: "https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon-2x.png",
        iconUrl: "https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon.png",
        shadowUrl: "https://unpkg.com/leaflet@1.9.4/dist/images/marker-shadow.png",
      });

      const map = L.map(containerRef.current, {
        zoomControl: interactive,
        dragging: interactive,
        scrollWheelZoom: false,
        doubleClickZoom: interactive,
        touchZoom: interactive,
        attributionControl: false,
      }).setView(config.center, config.zoom);

      mapRef.current = map;

      // Dark tile layer
      L.tileLayer("https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png", {
        maxZoom: 19,
      }).addTo(map);

      // Markers
      config.markers.forEach((m) => {
        const color = m.color || "#ef4444";
        const icon = L.divIcon({
          className: "pandyclaw-map-marker",
          html: `<div style="width:12px;height:12px;border-radius:50%;background:${color};border:2px solid white;box-shadow:0 0 8px ${color}80;"></div>`,
          iconSize: [12, 12],
          iconAnchor: [6, 6],
        });
        const marker = L.marker([m.lat, m.lng], { icon }).addTo(map);
        marker.bindTooltip(m.label, {
          permanent: interactive,
          direction: "top",
          className: "pandyclaw-map-tooltip",
          offset: [0, -8],
        });
      });

      // Lines
      config.lines?.forEach((line) => {
        L.polyline([line.from, line.to], {
          color: line.color || "#ef4444",
          weight: 2,
          opacity: 0.6,
          dashArray: line.dashed ? "6 4" : undefined,
        }).addTo(map);
      });
    }

    initMap();

    return () => {
      cancelled = true;
      if (mapRef.current) {
        (mapRef.current as { remove: () => void }).remove();
        mapRef.current = null;
      }
    };
  }, [config, interactive]);

  return (
    <div
      ref={containerRef}
      className={`w-full rounded-xl overflow-hidden ${className || ""}`}
      style={{ height: interactive ? 300 : 200 }}
    />
  );
}
