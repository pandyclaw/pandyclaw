'use client';
import { useIOSFixes } from './useIOSFixes';

export function IOSFixesProvider({ children }: { children: React.ReactNode }) {
  useIOSFixes();
  return <>{children}</>;
}
