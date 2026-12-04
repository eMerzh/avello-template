#let mois = (
  "janvier", "février", "mars", "avril", "mai", "juin",
  "juillet", "août", "septembre", "octobre", "novembre", "décembre",
)
#let jours = ("lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi", "dimanche")

#let aujourdhui() = {
  let jour = datetime.today()
  [#jours.at(jour.weekday() - 1) #jour.day() #mois.at(jour.month() - 1) #jour.year()]
}

#let marges = (top: 22.6mm, bottom: 21.5mm, left: 60mm, right: 12.5mm)
#let bord-gauche = 12.5mm
#let interligne = 13.9pt

#let lignes(taille, pas, contenu) = {
  set text(size: taille, top-edge: 1em, bottom-edge: 0em)
  set par(leading: pas - taille, spacing: pas - taille)
  contenu
}

#let fond-de-page = context {
  if here().page() == 1 {
    place(bottom + left, dx: bord-gauche, dy: -10mm, image("assets/logo.png", width: 65.7mm))
  }
  place(top + left, dx: 161.6mm, dy: 190mm, image("assets/motif.png", width: 34.8mm))
}

#let expediteur-bloc(lignes-expediteur) = place(
  top + left,
  dx: bord-gauche - marges.left,
  dy: 12.6mm,
  block(width: 45mm, lignes(7.5pt, 11.9pt, text(weight: "bold", lignes-expediteur.join(linebreak())))),
)

#let destinataire-bloc(organisation: none, contact: none, fonction: none, adresse: ()) = {
  let entrees = (organisation, if contact != none { strong(contact) }, fonction, ..adresse)
  place(
    top + left,
    dx: 105mm - marges.left,
    dy: 24mm,
    block(width: 85mm, lignes(9pt, 12.3pt, entrees.filter(entree => entree != none).join(linebreak()))),
  )
}

#let lettre(expediteur: (), destinataire: (:), date: none, salutation: none, corps) = {
  set page(paper: "a4", margin: marges, background: fond-de-page)
  set text(font: "Open Sans", size: 9pt, lang: "fr", region: "BE", hyphenate: false, top-edge: 1em, bottom-edge: 0em)
  set par(leading: interligne - 9pt, spacing: 2 * interligne - 9pt)

  place(bottom, float: true, clearance: 0pt, block(height: 47mm))
  expediteur-bloc(expediteur)
  destinataire-bloc(..destinataire)

  v(50mm)
  align(right, if date == none { aujourdhui() } else { date })
  block(above: interligne - 9pt, below: 4 * interligne - 9pt, salutation)
  corps
}
