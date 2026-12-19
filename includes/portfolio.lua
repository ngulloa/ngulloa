local function read_data(name)
  local file = assert(io.open("datos/" .. name .. ".json", "r"))
  local data = pandoc.json.decode(file:read("*a"))
  file:close()
  return data
end

local function escape(text)
  return (tostring(text):gsub("&", "&amp;"):gsub("<", "&lt;")
    :gsub(">", "&gt;"):gsub('"', "&quot;"))
end

local function link(url, label)
  return ('<a href="%s">%s</a>'):format(escape(url), escape(label))
end

local function contacts(location)
  local bio = read_data("contacto")
  local email = link("mailto:" .. bio.email, bio.email)
  local github = link("https://github.com/" .. bio.github, "@" .. bio.github)
  local function row(label, value)
    return ('<div><dt>%s</dt><dd>%s</dd></div>'):format(label, value)
  end
  local rows = row("Correo", email) .. row("GitHub", github)
  if location == "pagina" then
    rows = rows .. row("WhatsApp", link(bio.whatsapp.url, bio.whatsapp.label))
  end
  local class = location == "pagina" and "contact-options" or "profile-contact"
  return ('<dl class="%s">%s</dl>'):format(class, rows)
end

local function skills()
  local data = read_data("habilidades")
  local order = { "Python", "SQL", "C", "Kotlin", "R", "WordPress", "PHP", "GitHub",
    "Fusion360", "Odoo", "Git", "CSS", "HTML" }
  local items = {}
  for _, name in ipairs(order) do
    local score = data.skills[name]
    assert(score and score >= 0 and score <= data.scale and score % 1 == 0, name)
    local cells = {}
    for i = 1, data.scale do
      local state = i <= score and ' class="is-active"' or ""
      if i == score + 1 then state = ' class="is-next"' end
      cells[i] = "<i" .. state .. "></i>"
    end
    items[#items + 1] = ([[
<li><span class="skill-name">%s</span><span class="skill-segments" aria-hidden="true">%s</span>
<span class="skill-value"><span aria-hidden="true">%d/%d</span><span class="visually-hidden">%d de %d</span></span></li>]])
      :format(escape(name), table.concat(cells), score, data.scale, score, data.scale)
  end
  return ([[
<div role="complementary" class="profile-skills" aria-labelledby="profile-skills-title">
  <h2 id="profile-skills-title">Lenguajes y herramientas</h2>
  <p>Autodiagnóstico de habilidades</p>
  <ul class="skills-list" role="list">%s</ul>
  <p class="english-level"><img src="assets/ui/inglaterra-pixel.svg" alt="" width="30" height="20"> Inglés %s</p>
</div>]]):format(table.concat(items, "\n"), escape(data.english))
end

local function experience()
  local entries = read_data("experiencia")
  if #entries == 0 then return "" end
  local items = {}
  for _, entry in ipairs(entries) do
    local evidence = entry.evidencia
    assert(evidence.url:match("^https?://") or evidence.url:match("^[%w_-]+/"),
      "La evidencia debe enlazar a una URL HTTP(S) o a un recurso del sitio")
    items[#items + 1] = ([[
<article><h3>%s · %s</h3><p class="project-status">%s</p>
<p>%s</p><p><strong>Resultado.</strong> %s</p><p>%s</p></article>]])
      :format(escape(entry.rol), escape(entry.organizacion), escape(entry.periodo),
        escape(entry.contribucion), escape(entry.resultado), link(evidence.url, evidence.texto))
  end
  return ([[
<p><a href="#experiencia">Ver experiencia</a></p>
<section class="home-experience" aria-labelledby="experiencia">
  <h2 id="experiencia" tabindex="-1">Experiencia</h2>%s
</section>]]):format(table.concat(items, "\n"))
end

function RawBlock(block)
  if block.format ~= "html" then return end
  local content = block.text
    :gsub("<!%-%- contactos%-(%a+) %-%->", contacts)
    :gsub("<!%-%- habilidades %-%->", skills)
    :gsub("<!%-%- experiencia %-%->", experience)
  return pandoc.RawBlock("html", content)
end
