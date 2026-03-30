'use client';
import { useEffect } from 'react';

export function useIOSKeyboardDismiss() {
  useEffect(() => {
    const handleTouchStart = (e: TouchEvent) => {
      const target = e.target as HTMLElement;
      if (!['INPUT', 'TEXTAREA', 'SELECT', 'BUTTON', 'A', 'LABEL'].includes(target.tagName)) {
        const active = document.activeElement as HTMLElement;
        if (active && ['INPUT', 'TEXTAREA'].includes(active.tagName)) {
          active.blur();
        }
      }
    };
    document.addEventListener('touchstart', handleTouchStart, { passive: true });
    return () => document.removeEventListener('touchstart', handleTouchStart);
  }, []);
}

export function useIOSDynamicVH() {
  useEffect(() => {
    const setVH = () => {
      document.documentElement.style.setProperty('--vh', `${window.innerHeight * 0.01}px`);
    };
    setVH();
    window.addEventListener('resize', setVH);
    return () => window.removeEventListener('resize', setVH);
  }, []);
}

export function useIOSKeyboardDetect() {
  useEffect(() => {
    const vv = window.visualViewport;
    if (!vv) return;
    const handleResize = () => {
      const keyboardOpen = vv.height < window.innerHeight * 0.75;
      document.body.classList.toggle('keyboard-open', keyboardOpen);
    };
    vv.addEventListener('resize', handleResize);
    return () => vv.removeEventListener('resize', handleResize);
  }, []);
}

/* ── Round 2 hooks ──────────────────────────────────── */

export function useVisibilityRefresh() {
  useEffect(() => {
    const handleVisibility = () => {
      if (document.visibilityState === 'visible') {
        window.dispatchEvent(new CustomEvent('app-foreground'));
      }
    };
    const handlePageShow = (e: PageTransitionEvent) => {
      if (e.persisted) {
        window.dispatchEvent(new CustomEvent('app-foreground'));
      }
    };
    document.addEventListener('visibilitychange', handleVisibility);
    window.addEventListener('pageshow', handlePageShow);
    return () => {
      document.removeEventListener('visibilitychange', handleVisibility);
      window.removeEventListener('pageshow', handlePageShow);
    };
  }, []);
}

let scrollPosition = 0;

export function lockBodyScroll() {
  scrollPosition = window.scrollY;
  document.documentElement.style.setProperty('--scroll-position', `${scrollPosition}px`);
  document.body.classList.add('modal-open');
}

export function unlockBodyScroll() {
  document.body.classList.remove('modal-open');
  document.documentElement.style.removeProperty('--scroll-position');
  window.scrollTo(0, scrollPosition);
}

export function useBodyScrollLock(isLocked: boolean) {
  useEffect(() => {
    if (isLocked) {
      lockBodyScroll();
      return () => unlockBodyScroll();
    }
  }, [isLocked]);
}

export function useIOSFixes() {
  useIOSKeyboardDismiss();
  useIOSDynamicVH();
  useIOSKeyboardDetect();
  useVisibilityRefresh();
}
