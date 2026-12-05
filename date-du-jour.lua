local jours = { "dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi" }
local mois = {
  "janvier", "février", "mars", "avril", "mai", "juin",
  "juillet", "août", "septembre", "octobre", "novembre", "décembre",
}

function Meta(meta)
  if meta.date == nil then
    local aujourdhui = os.date("*t")
    meta.date = string.format("%s %d %s %d",
      jours[aujourdhui.wday], aujourdhui.day, mois[aujourdhui.month], aujourdhui.year)
  end
  return meta
end
