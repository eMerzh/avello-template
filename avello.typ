// Avello letter template: page layout, address blocks and text styles.
// Used through `lettre.typst` (Pandoc), see README.md.

// ── Brand ────────────────────────────────────────────────────────────────────

#let mauve = rgb("#47286D")
#let orange = rgb("#FF7D17")
#let gris-table = rgb("#C9C9C9")
#let gris-legende = rgb("#737373")

#let police = "Open Sans"
#let taille-texte = 9pt
// Baseline-to-baseline distance of the body text.
#let interligne = 13.9pt

// ── Page layout ──────────────────────────────────────────────────────────────

#let marges = (top: 22.6mm, bottom: 10mm, left: 60mm, right: 12.5mm)
// Left edge of the sender block and logo, which sit in the wide left margin.
#let bord-gauche = 12.5mm
// Height kept free at the bottom of page 1 for the logo and the address.
#let hauteur-logo = 47mm

// ── Dates ────────────────────────────────────────────────────────────────────

#let mois = (
  "janvier", "février", "mars", "avril", "mai", "juin",
  "juillet", "août", "septembre", "octobre", "novembre", "décembre",
)
#let jours = ("lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi", "dimanche")

// Today's date in French, e.g. "vendredi 4 décembre 2026".
#let date-du-jour() = {
  let jour = datetime.today()
  [#jours.at(jour.weekday() - 1) #jour.day() #mois.at(jour.month() - 1) #jour.year()]
}

// ── Helpers ──────────────────────────────────────────────────────────────────

// Sets text whose baselines are exactly `pas` apart. With top-edge 1em and
// bottom-edge 0em a line is `taille` tall, so the gap between lines is `pas - taille`.
#let lignes-calees(taille, pas, contenu) = {
  set text(size: taille, top-edge: 1em, bottom-edge: 0em)
  set par(leading: pas - taille, spacing: pas - taille)
  contenu
}

#let lignes-separees(entrees) = entrees.filter(entree => entree != none).join(linebreak())

// ── Page elements ────────────────────────────────────────────────────────────

// Logo on page 1, brand pattern on every page.
#let fond-de-page = context {
  if here().page() == 1 {
    place(bottom + left, dx: bord-gauche, dy: -10mm, image("assets/logo.png", width: 65.7mm))
  }
  place(top + left, dx: 161.6mm, dy: 190mm, image("assets/motif.png", width: 34.8mm))
}

// "2 / 3" at the bottom right, left out when the letter fits on one page.
#let numero-de-page = context {
  if counter(page).final().first() > 1 {
    set text(font: police, size: 7.5pt, fill: gris-legende)
    align(right + horizon, counter(page).display("1 / 1", both: true))
  }
}

// Keeps the body text from running over the logo on page 1.
#let reserver-place-logo = context {
  if here().page() == 1 {
    place(bottom, float: true, clearance: 0pt, block(height: hauteur-logo))
  }
}

// Positions below are relative to the text area, hence the `- marges.left`.
#let bloc-expediteur(lignes) = place(
  top + left,
  dx: bord-gauche - marges.left,
  dy: 12.6mm,
  block(width: 45mm, lignes-calees(7.5pt, 11.9pt, strong(lignes-separees(lignes)))),
)

#let bloc-destinataire(organisation: none, contact: none, fonction: none, adresse: ()) = place(
  top + left,
  dx: 105mm - marges.left,
  dy: 24mm,
  block(width: 85mm, lignes-calees(9pt, 12.3pt, lignes-separees(
    (organisation, if contact != none { strong(contact) }, fonction, ..adresse),
  ))),
)

// ── Text styles ──────────────────────────────────────────────────────────────

// Room a title needs at the bottom of a page: itself plus about three lines of text.
#let place-sous-titre = 6 * interligne

// Moves what follows to the next page when less than `hauteur` is left on the
// current one: an empty unbreakable block of that height is placed, then undone.
#let garder-place(hauteur, espace-avant) = {
  block(above: espace-avant, below: 0pt, breakable: false, height: hauteur)
  v(-hauteur)
}

// Title underlined by an orange rule. The rule is a block, so the spacing is set
// explicitly; otherwise it would get the default 1.2em block spacing.
#let titre-souligne(titre, taille, epaisseur) = {
  set text(fill: mauve, size: taille, weight: "bold", top-edge: "cap-height", bottom-edge: "baseline")
  garder-place(place-sous-titre, 2.2em)
  block(above: 0pt, below: 1.1em, sticky: true, stack(
    spacing: 0.6em,
    titre.body,
    line(length: 100%, stroke: epaisseur + orange),
  ))
}

#let styles-titres(corps) = {
  set heading(numbering: none, outlined: false)
  show heading.where(level: 1): titre => titre-souligne(titre, 13pt, 1pt)
  show heading.where(level: 2): titre => titre-souligne(titre, 12pt, 0.8pt)
  show heading.where(level: 3): titre => {
    set text(fill: mauve, size: 10pt, weight: "bold", top-edge: "cap-height", bottom-edge: "baseline")
    block(above: 0.6em, below: 0.25em, sticky: true, titre.body)
  }
  corps
}

#let styles-figures(corps) = {
  set figure(gap: 0.4em)
  show figure.caption: set text(fill: gris-legende, size: 8.5pt)
  show figure.caption: set align(left)
  corps
}

// Mauve header row with white bold text.
#let styles-tableaux(corps) = {
  set table(
    align: left,
    inset: 4pt,
    stroke: 0.5pt + gris-table,
    fill: (x, y) => if y == 0 { mauve },
  )
  show table.cell.where(y: 0): set text(fill: white, weight: "bold")
  corps
}

// ── Letter ───────────────────────────────────────────────────────────────────

// `date` defaults to today; `destinataire` takes the arguments of `bloc-destinataire`.
#let lettre(expediteur: (), destinataire: (:), date: none, salutation: none, corps) = {
  // Space between two lines of the same paragraph.
  let espace-ligne = interligne - taille-texte

  set page(
    paper: "a4",
    margin: marges,
    background: fond-de-page,
    footer: numero-de-page,
    footer-descent: 0pt,
  )
  set text(font: police, size: taille-texte, lang: "fr", region: "BE", hyphenate: false, top-edge: 1em, bottom-edge: 0em)
  // Paragraphs are separated by one blank line.
  set par(leading: espace-ligne, spacing: interligne + espace-ligne)
  show: styles-titres
  show: styles-figures
  show: styles-tableaux
  show link: set text(fill: mauve)
  show link: underline

  reserver-place-logo
  bloc-expediteur(expediteur)
  bloc-destinataire(..destinataire)

  v(50mm)
  align(right, if date == none { date-du-jour() } else { date })
  // Salutation on the line right after the date, then three blank lines.
  block(above: espace-ligne, below: 3 * interligne + espace-ligne, salutation)
  corps
}
