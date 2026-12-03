import { readFileSync } from 'node:fs'
import { resolve } from 'node:path'
import { describe, expect, it } from 'vitest'

import { RUTAS_INDEXABLES, SITIO_PUBLICO as SITIO, urlCanonica } from '@/lib/seoPublico'

const raiz = process.cwd()
const leer = (ruta: string) => readFileSync(resolve(raiz, ruta), 'utf8')

function pngSize(filePath: string): { width: number; height: number } {
  const buffer = readFileSync(filePath)
  return { width: buffer.readUInt32BE(16), height: buffer.readUInt32BE(20) }
}

describe('Indexación: sitemap, robots y tipo en Nginx (#515)', () => {
  it('el sitemap lista solo las páginas públicas de contenido, en XML válido', () => {
    const xml = leer('public/sitemap.xml')
    const doc = new DOMParser().parseFromString(xml, 'application/xml')

    expect(doc.querySelector('parsererror'), 'El sitemap no es XML válido').toBeNull()
    const locs = [...doc.getElementsByTagName('loc')].map((nodo) => nodo.textContent)
    expect(locs).toEqual(RUTAS_INDEXABLES.map(urlCanonica))
    expect(locs).not.toContain(`${SITIO}/politica`)
    expect(locs).not.toContain(`${SITIO}/login`)
  })

  it('robots.txt declara el sitemap de producción', () => {
    expect(leer('public/robots.txt')).toContain(`Sitemap: ${SITIO}/sitemap.xml`)
  })

  it('Nginx sirve /sitemap.xml como application/xml y no lo manda al index.html', () => {
    const nginx = leer('nginx.conf')
    const bloque = nginx.match(/location = \/sitemap\.xml \{([^}]*\{[^}]*\}[^}]*|[^}]*)\}/)

    expect(bloque, 'Falta location = /sitemap.xml').not.toBeNull()
    expect(bloque![1]).toContain('default_type application/xml;')
    expect(bloque![1]).not.toContain('index.html')
    expect(bloque![1]).not.toContain('try_files')
  })
})

describe('Indexación: etiquetas de la portada (#515)', () => {
  const html = () => leer('index.html')

  it('declara canonical, Open Graph y Twitter con la imagen de 1200 × 630', () => {
    const documento = html()
    expect(documento).toContain(`<link rel="canonical" href="${SITIO}/" />`)
    expect(documento).toContain('<meta property="og:title"')
    expect(documento).toContain('<meta property="og:description"')
    expect(documento).toContain(`<meta property="og:image" content="${SITIO}/og-margenx.png" />`)
    expect(documento).toContain('<meta property="og:image:width" content="1200" />')
    expect(documento).toContain('<meta property="og:image:height" content="630" />')
    expect(documento).toContain('<meta name="twitter:card" content="summary_large_image" />')
    expect(documento).toContain(`<meta name="twitter:image" content="${SITIO}/og-margenx.png" />`)
    expect(pngSize(resolve(raiz, 'public/og-margenx.png'))).toEqual({ width: 1200, height: 630 })
  })

  it('el título y la descripción usan voseo y nombran "Margen X" una sola vez, en el título', () => {
    const documento = html()
    const titulo = documento.match(/<title>([^<]*)<\/title>/)?.[1] ?? ''
    const descripcion = documento.match(/<meta name="description" content="([^"]*)" \/>/)?.[1] ?? ''

    expect(titulo).toBe('MargenX (Margen X) — Control de márgenes en tiempo real para comercios')
    expect(titulo.match(/Margen X/g)).toEqual(['Margen X'])
    expect(descripcion).toContain('Controlá')
    expect(descripcion).not.toMatch(/\bControla\b/)
    expect(descripcion).not.toContain('Margen X')
  })

  function grafoJsonLd(): Array<Record<string, unknown>> {
    const crudo = html().match(/<script type="application\/ld\+json">([\s\S]*?)<\/script>/)?.[1]
    expect(crudo, 'Falta el JSON-LD').toBeTruthy()
    return (JSON.parse(crudo!) as { '@graph': Array<Record<string, unknown>> })['@graph']
  }

  it('el JSON-LD declara WebSite y Organization con MargenX y los nombres alternativos', () => {
    const grafo = grafoJsonLd()

    expect(grafo.map((nodo) => nodo['@type']).sort()).toEqual(['Organization', 'WebSite'])
    for (const nodo of grafo) {
      expect(nodo.name).toBe('MargenX')
      expect(nodo.alternateName).toEqual(['Margen X', 'Margen-X'])
      expect(nodo.url).toBe(`${SITIO}/`)
    }
  })

  it('no declara SoftwareApplication: Google lo marca con errores sin precio ni calificaciones', () => {
    expect(grafoJsonLd().map((nodo) => nodo['@type'])).not.toContain('SoftwareApplication')
  })

  it('el logo de Organization es un archivo público de al menos 112 × 112', () => {
    const organizacion = grafoJsonLd().find((nodo) => nodo['@type'] === 'Organization')
    const logo = String(organizacion?.logo ?? '')

    expect(logo.startsWith(`${SITIO}/`)).toBe(true)
    const { width, height } = pngSize(resolve(raiz, 'public', logo.slice(SITIO.length + 1)))
    expect(width).toBeGreaterThanOrEqual(112)
    expect(height).toBeGreaterThanOrEqual(112)
  })
})
