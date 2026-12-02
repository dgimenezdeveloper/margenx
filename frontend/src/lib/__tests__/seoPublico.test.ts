import { beforeEach, describe, expect, it } from 'vitest'

import { RUTAS_INDEXABLES, SITIO_PUBLICO, aplicarCanonical, urlCanonica } from '@/lib/seoPublico'

describe('Canonical de las rutas públicas (#515)', () => {
  beforeEach(() => {
    document.head.innerHTML = ''
  })

  it('arma la URL canónica de la portada y de las otras páginas', () => {
    expect(urlCanonica('/')).toBe(`${SITIO_PUBLICO}/`)
    expect(urlCanonica('/instalar')).toBe(`${SITIO_PUBLICO}/instalar`)
    expect(urlCanonica('/privacidad')).toBe(`${SITIO_PUBLICO}/privacidad`)
    expect(urlCanonica('/login')).toBe(`${SITIO_PUBLICO}/login`)
  })

  it('las páginas del sitemap son la portada, la guía de instalación y la privacidad', () => {
    expect(RUTAS_INDEXABLES).toEqual(['/', '/instalar', '/privacidad'])
  })

  it('cada página pública corrige el canonical del shell, que apunta a la portada', () => {
    document.head.innerHTML = `<link rel="canonical" href="${SITIO_PUBLICO}/" />`
    for (const ruta of [...RUTAS_INDEXABLES, '/login']) {
      aplicarCanonical(ruta)
      const enlaces = document.querySelectorAll('link[rel="canonical"]')
      expect(enlaces).toHaveLength(1)
      expect(enlaces[0]?.getAttribute('href')).toBe(urlCanonica(ruta))
    }
  })

  it('crea el canonical si el shell no lo traía', () => {
    aplicarCanonical('/privacidad')
    expect(document.querySelector('link[rel="canonical"]')?.getAttribute('href')).toBe(`${SITIO_PUBLICO}/privacidad`)
  })

  it('no agrega noindex: /login queda fuera del sitemap pero se puede rastrear', () => {
    aplicarCanonical('/login')
    expect(document.querySelector('meta[name="robots"]')).toBeNull()
  })
})
