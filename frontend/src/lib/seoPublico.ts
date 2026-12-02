/** Origen canónico de producción. El sitemap y las etiquetas de index.html usan el mismo. */
export const SITIO_PUBLICO = 'https://margenx.tech'

/**
 * Páginas de contenido que lista `public/sitemap.xml`.
 * `/login` no entra: es la pantalla de ingreso, no una página para buscadores.
 */
export const RUTAS_INDEXABLES = ['/', '/instalar', '/privacidad'] as const

export function urlCanonica(ruta: string): string {
  return ruta === '/' ? `${SITIO_PUBLICO}/` : `${SITIO_PUBLICO}${ruta}`
}

/**
 * index.html es el mismo shell para todas las rutas y trae el canonical de la portada.
 * Cada página pública lo corrige al montar, así `/instalar` y `/privacidad` no quedan
 * como duplicados de `/` y el buscador las indexa por separado.
 */
export function aplicarCanonical(ruta: string): void {
  let canonical = document.querySelector<HTMLLinkElement>('link[rel="canonical"]')
  if (!canonical) {
    canonical = document.createElement('link')
    canonical.rel = 'canonical'
    document.head.appendChild(canonical)
  }
  canonical.href = urlCanonica(ruta)
}
