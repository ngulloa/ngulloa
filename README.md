# Portafolio de Nicolás Ulloa Gatica

Sitio estático en Quarto con nueve fichas de proyectos, trayectoria, material docente y contacto.

## Edición

- `index.qmd` contiene la presentación, «Actualmente» y los proyectos destacados.
- `projects/index.qmd` define el catálogo. Cada ficha se edita en `projects/<proyecto>/index.qmd`.
- `trayectoria.qmd`, `teaching/index.qmd` y `contacto.qmd` reúnen formación, colaboraciones, docencia y contacto.
- `datos/contacto.json` y `datos/habilidades.json` contienen los datos del perfil.
- Para activar Experiencia en Inicio, añade entradas a `datos/experiencia.json` siguiendo `datos/experiencia.ejemplo.json`. Incluye una URL de evidencia y su texto descriptivo. Con el arreglo vacío se omiten el bloque y su enlace.
- `_quarto.yml` define la navegación, el buscador y las rutas publicables. El selector de tema está en `includes/theme.html` y la apariencia en `styles/`.

## Desarrollo y publicación

```sh
quarto render
quarto preview
```

`main` contiene las fuentes y `gh-pages` recibe el resultado del render para servirlo bajo [GitHub Pages](https://ngulloa.github.io/ngulloa/). `_site/` y `.quarto/` están ignorados en las fuentes.
