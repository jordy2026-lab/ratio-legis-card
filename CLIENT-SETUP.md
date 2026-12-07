# Guía de personalización de tarjetas digitales

Esta guía se aplica a la rama de trabajo `master-template`.

## 1. Elegir una identidad visual

El motor Linkyee incluye ocho temas listos para usar. Cambia el valor `theme` en `config.yml`:

| Tema | Estética | Uso sugerido |
|---|---|---|
| `default` | Tarjeta clásica | Empresas y servicios generales |
| `minimal-mono` | Minimalista y tipográfica | Consultores y profesionales |
| `editorial-serif` | Editorial con serifas | Firmas, autores y marcas premium |
| `neo-brutalism` | Gráfico y expresivo | Marcas creativas |
| `glassmorphism` | Cristal translúcido | Servicios modernos y agencias |
| `terminal-retro` | Terminal retro | Tecnología y perfiles técnicos |
| `paper-card` | Tarjetas suaves y coloridas | Creadores y emprendimientos |
| `newsprint` | Diseño de periódico | Editoriales y publicaciones |

Las categorías comerciales son recomendaciones de selección, no temas adicionales. El selector visual para clientes se desarrollará en una fase posterior.

## 2. Imagen

Por defecto, `avatar` apunta a `./images/avatar-placeholder.svg`. Cada tema contiene este recurso neutral en `themes/<tema>/images/`.

Para personalizar una tarjeta, reemplaza el archivo del tema elegido por el logo o retrato autorizado del cliente, conservando el nombre `avatar-placeholder.svg`, o actualiza `avatar` y coloca el archivo correspondiente dentro de la carpeta de imágenes del tema.

## 3. Datos del negocio

Completa en `config.yml`:
- `title`: título de la página.
- `name`: nombre comercial o profesional.
- `tagline`: descripción aprobada por el cliente.
- `footer` y `copyright`: textos legales/comerciales aprobados.

No publiques datos de ejemplo como si fueran reales.

## 4. Contactos y redes

Las listas `links` y `socials` empiezan vacías (`[]`). Agrega únicamente URLs y datos confirmados por el cliente. Si el cliente no proporciona un canal, déjalo fuera.

Ejemplo de teléfono:
```yaml
links:
  - link:
      icon: "fa-solid fa-phone"
      text: "Llamar"
      url: "tel:+573001234567"
      alt: "Llamar al negocio"
      title: "Contacto telefónico"
      target: "_blank"
```

Ejemplo de WhatsApp:
```yaml
  - link:
      icon: "fa-brands fa-whatsapp"
      text: "WhatsApp"
      url: "https://wa.me/573001234567"
      alt: "Contactar por WhatsApp"
      title: "WhatsApp"
      target: "_blank"
```

Usa el número internacional sin espacios, signos ni guiones en la URL de WhatsApp.

## 5. Publicación segura

El workflow separa dos tareas:
- `validate`: genera el sitio para comprobar que la configuración y el tema compilan.
- `deploy`: publica únicamente cuando la referencia ejecutada es `main`.

Una ejecución manual desde `master-template` debe validar el sitio, pero no publicar en `gh-pages`.

## 6. Lista de control antes de entregar

- [ ] Nombre y descripción aprobados por el cliente.
- [ ] Logo o retrato autorizado.
- [ ] Teléfono y WhatsApp probados.
- [ ] Correo, web y redes probados.
- [ ] Canales no proporcionados omitidos.
- [ ] Tema comprobado en móvil y escritorio.
- [ ] Build de validación exitoso.
- [ ] Publicación realizada desde la rama de producción autorizada.
