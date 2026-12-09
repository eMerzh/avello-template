# Courrier Avello

Écrire une lettre Avello en Markdown et la convertir en PDF avec la mise en page du modèle officiel : logo et coordonnées de l'asbl en bas de la première page, motifs « AV » sur toutes les pages, destinataire placé pour une enveloppe à fenêtre, pages numérotées en bas à droite (« 2 / 3 ») dès que la lettre dépasse une page.

## Prérequis

- [Pandoc](https://pandoc.org) 3 ou plus récent
- [Typst](https://typst.app) 0.15 ou plus récent : `brew install typst`

La police Open Sans est fournie dans `fonts/` : rien à installer.

## Utilisation

Écrire la lettre dans un fichier Markdown (voir `exemple.md`), puis, depuis ce dossier :

```sh
pandoc lettre.md -o lettre.pdf --template=lettre.typst --pdf-engine=typst --pdf-engine-opt=--font-path=fonts
```

Variante HTML : la lettre s'ouvre dans un navigateur, découpée en pages A4 par
[Paged.js](https://pagedjs.org), et s'imprime en PDF avec Cmd+P (marges : aucune,
graphiques d'arrière-plan : activés).

```sh
pandoc lettre.md -s -o lettre.html --embed-resources --template=lettre.html --css=avello.css --lua-filter=date-du-jour.lua
```

`--embed-resources` intègre CSS, polices, images et Paged.js dans le fichier HTML.
Sans cette option, le HTML pointe vers `avello.css` (pratique pour ajuster le style),
mais doit être servi en HTTP, Paged.js ne pouvant pas lire le CSS depuis `file://` :
`python3 -m http.server`, puis http://localhost:8000/lettre.html.

Les titres reprennent le mauve Avello avec un filet orange. Les en-têtes des
tableaux ont un fond mauve et un texte blanc gras ; les cellules sont alignées
à gauche avec des bordures grises. Les couleurs et les styles se règlent dans
`avello.typ`.

## Champs de la lettre

```yaml
---
expediteur:                      # bloc de la locale, en haut à gauche
  - Avello
  - Locale de Namur
  - Rue de Fer 1
  - 5000 Namur
  - T +32 81 00 00 00
  - namur@avello.org
destinataire:
  organisation: Ville de Namur
  contact: Madame Jeanne Dupont  # affiché en gras
  fonction: Échevine de la Mobilité
  adresse:
    - Esplanade de l'Hôtel de Ville 1
    - 5000 Namur
date: 4 décembre 2026            # facultatif, date du jour en français par défaut
salutation: Madame l'Échevine,   # facultatif
---

Corps de la lettre, un paragraphe par bloc de texte.
```

Tous les champs acceptent le formatage Markdown (`*italique*`, `**gras**`). Le gras italique n'a pas de fichier de police dédié : préférer l'un ou l'autre.

## Fichiers

| Fichier | Rôle |
|---|---|
| `avello.typ` | Mise en page : marges, logo, motifs, blocs d'adresse, interligne, date |
| `lettre.typst` | Template Pandoc qui transmet les champs YAML à `avello.typ` |
| `lettre.html`, `avello.css` | Variante HTML : template Pandoc et mise en page pour Paged.js |
| `date-du-jour.lua` | Filtre Pandoc : date du jour en français si `date` est absent |
| `assets/` | Logo et motif, extraits du modèle Word |
| `fonts/` | Open Sans : regular, bold, italic |
| `exemple.md` | Lettre d'exemple |

Les positions et tailles se règlent dans `avello.typ`.
