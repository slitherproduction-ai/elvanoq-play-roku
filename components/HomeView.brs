' Inicio em formato de hub: menu com icones no topo, destaque largo e duas fileiras.
' O foco fica no AppShell; esta tela recebe as teclas por handleKey().
sub init()
    i18nAttach(m.top)
    m.heroArt = m.top.findNode("heroArt")
    m.heroPortrait = m.top.findNode("heroPortrait")
    m.eyebrow = m.top.findNode("eyebrow")
    m.heroTitle = m.top.findNode("heroTitle")
    m.heroMeta = m.top.findNode("heroMeta")
    m.heroDescription = m.top.findNode("heroDescription")
    m.watchButton = m.top.findNode("watchButton")
    m.detailsButton = m.top.findNode("detailsButton")
    m.watchLabel = m.top.findNode("watchLabel")
    m.detailsLabel = m.top.findNode("detailsLabel")
    m.actionFocus = m.top.findNode("actionFocus")
    m.heroTimer = m.top.findNode("heroTimer")
    m.navGroup = m.top.findNode("navGroup")
    m.navClock = m.top.findNode("navClock")
    m.navClock.font = appFont(22, "semibold")
    m.navClock.color = "0xEEF2F8FF"
    m.watchIcon = m.top.findNode("watchIcon")
    m.measure = m.top.findNode("measure")
    m.newsGroup = m.top.findNode("newsGroup")
    m.clockTimer = m.top.findNode("clockTimer")
    m.clockTimer.observeField("fire", "updateClock")
    m.heroFocusTimer = m.top.findNode("heroFocusTimer")
    m.heroFocusTimer.observeField("fire", "onHeroFocusTimer")
    m.heroFocusItem = invalid
    m.heroPinned = false
    m.continueTitle = m.top.findNode("continueTitle")
    m.continueHint = m.top.findNode("continueHint")
    m.continueGrid = m.top.findNode("continueGrid")
    m.resumeTitle = m.top.findNode("resumeTitle")
    m.resumeHint = m.top.findNode("resumeHint")
    m.resumeGrid = m.top.findNode("resumeGrid")
    m.resumeGroup = m.top.findNode("resumeGroup")
    m.resumeBars = m.top.findNode("resumeBars")
    m.resumeItems = []
    m.resumeIndex = 0
    m.resumeOffset = 0
    m.continueItems = []
    m.catalogItems = []
    m.resumeTitle.font = appFont(25, "semibold")
    m.resumeTitle.color = "0xEEF2F8FF"
    m.resumeHint.font = appFont(20, "regular")
    m.resumeHint.color = "0x8C97A8FF"
    m.emptyState = m.top.findNode("emptyState")
    m.dots = [m.top.findNode("dot0"), m.top.findNode("dot1"), m.top.findNode("dot2")]

    m.eyebrow.font = appFont(20, "regular")
    m.eyebrow.color = "0xB8C1CEFF"
    m.heroTitle.font = appFont(52, "bold")
    m.heroTitle.color = "0xEEF2F8FF"
    m.heroMeta.font = appFont(20, "regular")
    m.heroMeta.color = "0xB8C1CEFF"
    m.heroDescription.font = appFont(22, "regular")
    m.heroDescription.color = "0xB8C1CEFF"
    m.watchLabel.font = appFont(22, "semibold")
    m.watchLabel.color = "0x080B11FF"
    m.detailsLabel.font = appFont(22, "medium")
    m.detailsLabel.color = "0xEEF2F8FF"
    m.continueTitle.font = appFont(25, "semibold")
    m.continueTitle.color = "0xEEF2F8FF"
    m.continueHint.font = appFont(20, "regular")
    m.continueHint.color = "0x8C97A8FF"
    m.emptyState.font = appFont(24, "regular")
    m.emptyState.color = "0x8C97A8FF"

    ' Menu: indice da secao no AppShell (0 = Inicio, 1 = TV ao Vivo ... 6 = Ajustes).
    ' A Busca continua dentro de Filmes e Series.
    m.tileDefs = [
        { section: 0, title: "Início", icon: "pkg:/images/icon_home.png", width: 140 },
        { section: 1, title: "TV ao Vivo", icon: "pkg:/images/icon_live.png", width: 190 },
        { section: 2, title: "Filmes", icon: "pkg:/images/icon_movies.png", width: 148 },
        { section: 3, title: "Séries", icon: "pkg:/images/icon_series.png", width: 144 },
        { section: 5, title: "Minha Lista", icon: "pkg:/images/icon_list.png", width: 198 },
        { section: 6, title: "Ajustes", icon: "pkg:/images/icon_settings.png", width: 156 }
    ]
    buildTiles()

    m.selectedAction = 0
    m.focusArea = 1
    m.tileIndex = 0
    m.continueIndex = 0
    m.continueOffset = 0
    m.heroCandidates = []
    m.heroIndex = 0
    m.heroArtCache = {}
    m.isActive = true
    m.showFocus = true
    m.page = m.top.findNode("page")
    m.scrollAnimation = m.top.findNode("scrollAnimation")
    m.scrollInterpolator = m.top.findNode("scrollInterpolator")
    m.pageOffset = 0
    m.heroTimer.observeField("fire", "onHeroTimerFired")
    updateFocusArea()
end sub

sub buildTiles()
    group = m.navGroup
    m.tileBackgrounds = []
    m.tileRings = []
    m.tileLines = []
    m.tileLabels = []
    m.tileIcons = []
    m.tileX = []
    x = 253
    lastIndex = m.tileDefs.count() - 1
    for index = 0 to lastIndex
        definition = m.tileDefs[index]
        ' Ajustes fica sozinho a direita, antes do relogio.
        if index = lastIndex then x = 1600
        background = group.createChild("RoundRect")
        background.translation = [x, 0]
        background.width = definition.width
        background.height = 55
        background.radius = 14
        background.color = "0x00000000"
        ring = group.createChild("RoundRect")
        ring.translation = [x, 0]
        ring.width = definition.width
        ring.height = 55
        ring.radius = 14
        ring.stroke = 2
        ring.color = "0xEEF2F88C"
        ring.visible = false
        ' Aba ativa: sublinhado de 3 px (canvas: inset 0 -2px 0 #EEF2F8).
        line = group.createChild("Rectangle")
        line.translation = [x, 52]
        line.width = definition.width
        line.height = 3
        line.color = "0xEEF2F8FF"
        line.visible = definition.section = 0
        icon = group.createChild("Poster")
        icon.uri = definition.icon
        icon.width = 26
        icon.height = 26
        icon.translation = [x + 20, 15]
        label = group.createChild("Label")
        label.text = definition.title
        label.font = appFont(22, "medium")
        if definition.section = 0 then label.font = appFont(22, "semibold")
        label.color = "0xB8C1CEFF"
        label.width = definition.width - 70
        label.height = 55
        label.vertAlign = "center"
        label.translation = [x + 58, 0]
        m.tileBackgrounds.push(background)
        m.tileRings.push(ring)
        m.tileLines.push(line)
        m.tileLabels.push(label)
        m.tileIcons.push(icon)
        m.tileX.push(x)
        x = x + definition.width + 9
    end for
    updateClock()
    m.clockTimer.control = "start"
end sub

sub updateClock()
    now = CreateObject("roDateTime")
    now.ToLocalTime()
    hours = now.GetHours()
    minutes = now.GetMinutes()
    text = hours.ToStr() + ":"
    if hours < 10 then text = "0" + text
    if minutes < 10 then text = text + "0"
    m.navClock.text = text + minutes.ToStr()
end sub

' Parar sobre um poster de "Novidades para voce" leva o titulo ao destaque
' (0,3 s depois de parar, para rolar rapido nao buscar imagem a cada tecla).
sub scheduleHeroFocus(item as Object)
    m.heroFocusItem = item
    m.heroFocusTimer.control = "stop"
    m.heroFocusTimer.control = "start"
end sub

sub onHeroFocusTimer()
    item = m.heroFocusItem
    if item = invalid or not m.isActive then return
    if m.hero <> invalid and m.hero.id = item.id then return
    eyebrow = "Filme"
    if item.type = "series" then eyebrow = "Série"
    m.heroPinned = true
    m.heroTimer.control = "stop"
    renderHero({ item: item, eyebrow: eyebrow })
end sub

sub setCatalog(payload as Object)
    if payload = invalid or type(payload) <> "roAssociativeArray" then return
    m.xtream = payload.xtream
    items = payload.items
    m.catalogItems = items
    if items = invalid then m.catalogItems = []
    if items = invalid or items.count() = 0 then
        m.heroTimer.control = "stop"
        m.heroCandidates = []
        m.continueItems = []
        m.resumeItems = []
        renderRails()
        m.emptyState.visible = true
        m.emptyState.text = "Sua lista será exibida aqui assim que a sincronização for concluída."
        return
    end if
    m.emptyState.visible = false
    state = loadLocalState()
    continueItems = resolveLocalItems(state.continue_watching, items)
    favoriteItems = resolveLocalItems(state.favorites, items)
    m.heroTimer.control = "stop"
    m.heroPinned = false
    m.heroCandidates = uniqueHeroCandidates(continueItems, favoriteItems, items)
    m.heroIndex = 0
    if m.heroCandidates.count() > 0 then renderHero(m.heroCandidates[0])
    m.continueTitle.text = "Novidades para você"
    m.continueHint.text = "Filmes e séries adicionados recentemente"
    recentSource = items
    if payload.recent <> invalid and type(payload.recent) = "roArray" and payload.recent.count() > 0 then recentSource = payload.recent
    orderedType = type(payload.recentOrdered)
    ordered = (orderedType = "roBoolean" or orderedType = "Boolean") and payload.recentOrdered
    m.continueItems = recentTitles(recentSource, 30, ordered)
    m.continueIndex = minHome(m.continueIndex, m.continueItems.count() - 1)
    if m.continueIndex < 0 then m.continueIndex = 0
    m.continueOffset = minHome(m.continueOffset, m.continueIndex)
    refreshContinueWatching()
    renderRails()
    renderDots()
    if m.isActive and m.heroCandidates.count() > 1 and not m.heroPinned then m.heroTimer.control = "start"
end sub

' ---------- Destaque ----------

function uniqueHeroCandidates(continueItems as Object, favoriteItems as Object, catalogItems as Object) as Object
    ' Como no Android: o destaque prefere filmes e series; canais so se nao houver outros.
    titles = []
    for each item in catalogItems
        if item.type = "movies" or item.type = "series" then titles.push(item)
    end for
    source = titles
    if source.count() = 0 then source = catalogItems
    candidates = []
    appendSingleHeroCandidate(candidates, featuredItem(source), "Destaque da semana")
    appendSingleHeroCandidate(candidates, newestItem(source), "Recém-adicionado")
    appendSingleHeroCandidate(candidates, highestRatedItem(source), "Mais bem avaliado")
    appendHeroCandidate(candidates, continueItems, "Continue assistindo")
    appendHeroCandidate(candidates, source, "Destaque ELVANOQ")
    while candidates.count() > 3
        candidates.pop()
    end while
    return candidates
end function

' Novidades prontas em segundo plano: troca so a fileira, sem mexer no destaque.
sub setRecentTitles(payload as Object)
    if payload = invalid or type(payload) <> "roAssociativeArray" then return
    items = payload.items
    if items = invalid or type(items) <> "roArray" or items.count() = 0 then return
    if m.catalogItems = invalid or m.catalogItems.count() = 0 then return
    m.continueItems = recentTitles(items, 30, true)
    m.continueIndex = minHome(m.continueIndex, m.continueItems.count() - 1)
    if m.continueIndex < 0 then m.continueIndex = 0
    m.continueOffset = minHome(m.continueOffset, m.continueIndex)
    renderRails()
end sub

' Filmes e series ordenados do mais recente para o mais antigo.
' ordered = true: a lista ja vem na ordem final (regra do Android), nao reordena.
function recentTitles(items as Object, limit as Integer, ordered = false as Boolean) as Object
    titles = []
    for each item in items
        if item.type = "movies" or item.type = "series" then
            entry = {}
            entry.item = item
            entry.added = 0
            if item.added_at <> invalid then entry.added = safeTrim(item.added_at).ToInt()
            titles.push(entry)
        end if
    end for
    if not ordered then titles.SortBy("added", "r")
    ' Versoes do mesmo titulo (DUB/LEG/[L]/Dual/4K...) viram uma so, como o
    ' dedupeTitleVariants do Android: fica na posicao da primeira e, entre as
    ' versoes, a preferida e Dublado > sem marca > Nacional > Legendado.
    result = []
    positions = {}
    tools = titleVariantTools()
    for each entry in titles
        key = titleGroupKey(entry.item.title, tools)
        if key = "" then key = "#" + safeTrim(entry.item.id)
        if positions.DoesExist(key) then
            index = positions[key]
            if titleVariantRank(entry.item.title, tools) < titleVariantRank(result[index].title, tools) then result[index] = entry.item
        else if result.count() < limit then
            positions[key] = result.count()
            result.push(entry.item)
        end if
    end for
    return result
end function

' ---------- Versoes do mesmo titulo (Android: features/catalog/display.ts) ----------
function titleVariantTools() as Object
    return {
        split: CreateObject("roRegex", "[^a-z0-9]+", ""),
        year: CreateObject("roRegex", "^(19|20)[0-9][0-9]$", ""),
        noise: { fhd: true, "4k": true, uhd: true, hd: true, hq: true, sdr: true, hdr: true, hdr10: true, hevc: true, h265: true, h264: true, x265: true, x264: true, dublado: true, dublada: true, legendado: true, legendada: true, dual: true },
        legShort: { l: true, leg: true, legendado: true, legendada: true, sub: true, legendas: true },
        dubShort: { d: true, dub: true, dublado: true, dublada: true },
        nacShort: { nac: true, nacional: true },
        legWords: { legendado: true, legendada: true },
        dubWords: { dublado: true, dublada: true },
        nacWords: { nacional: true },
        accents: [["áàâãäåÁÀÂÃÄÅ", "a"], ["éèêëÉÈÊË", "e"], ["íìîïÍÌÎÏ", "i"], ["óòôõöÓÒÔÕÖ", "o"], ["úùûüÚÙÛÜ", "u"], ["çÇ", "c"], ["ñÑ", "n"], ["ýÿÝ", "y"]]
    }
end function

' Palavras minusculas, sem acentos e sem pontuacao.
function titleWords(value as Dynamic, tools as Object) as Object
    text = lcase(safeTrim(value))
    folded = ""
    for index = 1 to len(text)
        character = mid(text, index, 1)
        if asc(character) > 127 then
            for each group in tools.accents
                if instr(1, group[0], character) > 0 then
                    character = group[1]
                    exit for
                end if
            end for
        end if
        folded = folded + character
    end for
    output = []
    for each token in tools.split.Split(folded)
        if token <> "" then output.push(token)
    end for
    return output
end function

' Separa o texto fora de [ ] / ( ) dos trechos de dentro.
function titleEnclosed(value as Dynamic) as Object
    title = safeTrim(value)
    result = { text: "", enclosed: [] }
    depth = 0
    current = ""
    for index = 1 to len(title)
        character = mid(title, index, 1)
        if character = "[" or character = "(" then
            if depth = 0 then current = ""
            depth = depth + 1
        else if (character = "]" or character = ")") and depth > 0 then
            depth = depth - 1
            if depth = 0 then result.enclosed.push(current)
            result.text = result.text + " "
        else if depth > 0 then
            current = current + character
        else
            result.text = result.text + character
        end if
    end for
    return result
end function

function titleTagOnly(part as String, tools as Object) as Boolean
    for each token in titleWords(part, tools)
        if not (tools.noise.DoesExist(token) or tools.legShort.DoesExist(token) or tools.dubShort.DoesExist(token) or tools.nacShort.DoesExist(token) or tools.year.IsMatch(token)) then return false
    end for
    return true
end function

function titleGroupKey(title as Dynamic, tools as Object) as String
    parts = titleEnclosed(title)
    text = parts.text
    for each part in parts.enclosed
        if not titleTagOnly(part, tools) then text = text + " " + part
    end for
    key = ""
    for each token in titleWords(text, tools)
        if not tools.noise.DoesExist(token) then
            if key <> "" then key = key + " "
            key = key + token
        end if
    end for
    return key
end function

' 0 Dublado, 1 sem marca, 2 Nacional, 3 Legendado.
function titleVariantRank(title as Dynamic, tools as Object) as Integer
    parts = titleEnclosed(title)
    for each part in parts.enclosed
        for each token in titleWords(part, tools)
            if tools.legShort.DoesExist(token) then return 3
            if tools.dubShort.DoesExist(token) then return 0
            if tools.nacShort.DoesExist(token) then return 2
        end for
    end for
    for each token in titleWords(parts.text, tools)
        if tools.legWords.DoesExist(token) then return 3
        if tools.dubWords.DoesExist(token) then return 0
        if tools.nacWords.DoesExist(token) then return 2
    end for
    return 1
end function

function newestItem(items as Object) as Object
    best = invalid
    bestValue = 0
    for each item in items
        value = 0
        if item.added_at <> invalid then value = safeTrim(item.added_at).ToInt()
        if value > bestValue then
            best = item
            bestValue = value
        end if
    end for
    return best
end function

function featuredItem(items as Object) as Object
    for each item in items
        if item.featured <> invalid then
            value = lcase(safeTrim(item.featured))
            if value = "true" or value = "1" or value = "yes" then return item
        end if
    end for
    return invalid
end function

function highestRatedItem(items as Object) as Object
    best = invalid
    bestValue = -1
    for each item in items
        if item.rating <> invalid and safeTrim(item.rating) <> "" then
            value = val(safeTrim(item.rating))
            if value > bestValue then
                best = item
                bestValue = value
            end if
        end if
    end for
    return best
end function

sub appendSingleHeroCandidate(target as Object, candidate as Object, eyebrow as String)
    if candidate = invalid then return
    for each existing in target
        if existing.item.id = candidate.id then return
    end for
    target.push({ item: candidate, eyebrow: eyebrow })
end sub

sub appendHeroCandidate(target as Object, source as Object, eyebrow as String)
    if source = invalid or source.count() = 0 then return
    appendSingleHeroCandidate(target, source[0], eyebrow)
end sub

sub renderHero(candidate as Object)
    if candidate = invalid or candidate.item = invalid then return
    hero = candidate.item
    m.hero = hero
    m.eyebrow.text = candidate.eyebrow
    m.heroTitle.text = hero.title
    m.heroMeta.text = heroMetaText(hero)
    if hero.plot <> invalid and safeTrim(hero.plot) <> "" then
        m.heroDescription.text = safeTrim(hero.plot)
    else
        m.heroDescription.text = "Disponível na sua lista autorizada."
    end if
    m.watchLabel.text = "Assistir"
    art = ""
    if hero.backdrop <> invalid and safeTrim(hero.backdrop) <> "" then art = safeTrim(hero.backdrop)
    if hero.logo <> invalid and art = hero.logo then art = ""
    if art = "" and m.heroArtCache[hero.id] <> invalid then art = m.heroArtCache[hero.id]
    m.heroPosterUrl = ""
    if hero.logo <> invalid then m.heroPosterUrl = hero.logo
    showHeroArt(art)
    ' Filmes Xtream nao trazem imagem larga na lista: busca no get_vod_info.
    if hero.type = "movies" and m.heroArtCache[hero.id] = invalid then requestVodInfo(hero)
    updateActionCopy()
    renderDots()
end sub

' Arte do destaque: imagem larga (com reserva do TMDB). A capa vertical so
' preenche o destaque quando e do TMDB, pedida em 1280 px; capa pequena do
' servidor ampliada ficava borrada, entao ela aparece inteira a direita.
' Canvas: "ano · categoria".
function heroMetaText(hero as Object) as String
    parts = []
    if hero.year <> invalid and safeTrim(hero.year) <> "" then parts.push(safeTrim(hero.year))
    if hero.category <> invalid and safeTrim(hero.category) <> "" then parts.push(safeTrim(hero.category))
    text = ""
    for each part in parts
        if text <> "" then text = text + " · "
        text = text + part
    end for
    return text
end function

' Botoes do destaque no tamanho do texto: 29 + icone 22 + 12 + texto + 29.
sub layoutActions()
    m.measure.font = m.watchLabel.font
    m.measure.text = m.watchLabel.text
    watchWidth = 29 + 22 + 12 + Int(m.measure.boundingRect().width) + 29
    m.measure.font = m.detailsLabel.font
    m.measure.text = m.detailsLabel.text
    listWidth = 29 + Int(m.measure.boundingRect().width) + 29
    m.watchButton.width = watchWidth
    m.watchLabel.width = watchWidth - 63
    m.detailsButton.translation = [70 + watchWidth + 14, 429]
    m.detailsButton.width = listWidth
    m.detailsLabel.translation = [70 + watchWidth + 14, 429]
    m.detailsLabel.width = listWidth
    m.watchWidth = watchWidth
    m.listWidth = listWidth
end sub

sub showHeroArt(wide as String)
    urls = []
    if wide <> "" then urls.push(sizedImageFor(wide, "backdrop"))
    if isTmdbImage(m.heroPosterUrl) then urls.push(sizedImageFor(m.heroPosterUrl, "backdrop"))
    m.heroPortrait.visible = false
    m.heroPortrait.uri = ""
    m.heroArt.visible = true
    if not setImageChain(m.heroArt, urls) then showHeroPortrait()
end sub

sub showHeroPortrait()
    m.heroArt.visible = false
    if m.heroPosterUrl = invalid or m.heroPosterUrl = "" then return
    m.heroPortrait.visible = true
    if not setImageChain(m.heroPortrait, [sizedImageFor(m.heroPosterUrl, "detail")]) then m.heroPortrait.visible = false
end sub

sub onImageChainStatus(event as Object)
    if advanceImageChain(event) then return
    if event.getRoSGNode().id = "heroArt" then
        showHeroPortrait()
    else
        m.heroPortrait.visible = false
    end if
end sub

sub requestVodInfo(hero as Object)
    if hero.stream_url = invalid or instr(1, hero.stream_url, "/movie/") = 0 then return
    task = CreateObject("roSGNode", "VodInfoService")
    task.streamUrl = hero.stream_url
    task.itemId = hero.id
    task.observeField("result", "onVodInfo")
    m.vodInfoTask = task
    task.control = "RUN"
end sub

sub onVodInfo(event as Object)
    result = event.getRoSGNode().result
    if result = invalid or result.itemId = invalid then return
    m.heroArtCache[result.itemId] = ""
    if result.backdrop <> invalid and result.backdrop <> "" then m.heroArtCache[result.itemId] = result.backdrop
    if m.hero = invalid or m.hero.id <> result.itemId then return
    if result.backdrop <> invalid and result.backdrop <> "" then showHeroArt(result.backdrop)
    if result.plot <> invalid and result.plot <> "" then m.heroDescription.text = result.plot
end sub

sub renderDots()
    count = m.heroCandidates.count()
    for index = 0 to 2
        dot = m.dots[index]
        ' Canvas sem pontos do carrossel.
        dot.visible = false
        if index = m.heroIndex then
            dot.color = "0x7FB2FFFF"
        else
            dot.color = "0x8C97A880"
        end if
    end for
end sub

sub onHeroTimerFired()
    if not m.isActive or m.heroCandidates.count() < 2 or m.heroPinned then return
    ' Nao troca o destaque enquanto o usuario esta nos botoes dele.
    if m.focusArea = 0 then return
    m.heroIndex = m.heroIndex + 1
    if m.heroIndex >= m.heroCandidates.count() then m.heroIndex = 0
    renderHero(m.heroCandidates[m.heroIndex])
end sub

' ---------- Foco e teclas ----------

sub setActive(active as Boolean)
    m.isActive = active
    if active then
        refreshContinueWatching()
    else if m.resumeTask <> invalid then
        m.resumeTask.unobserveField("result")
        m.resumeTask.control = "STOP"
        m.resumeTask = invalid
    end if
    if active and m.heroCandidates.count() > 1 and not m.heroPinned then
        m.heroTimer.control = "start"
    else
        m.heroTimer.control = "stop"
    end if
    updateFocusArea()
end sub

sub setFocusVisible(visible as Boolean)
    m.showFocus = visible
    updateFocusArea()
end sub

' Volta ao Inicio com o foco no bloco da secao de origem.
sub focusTile(section as Integer)
    for index = 0 to m.tileDefs.count() - 1
        if m.tileDefs[index].section = section then m.tileIndex = index
    end for
    m.focusArea = 1
    updateFocusArea()
end sub

function handleKey(event as Object) as Boolean
    if event.press <> true then return false
    key = event.key
    if key = "back" then return false
    ' Ordem vertical: menu (1) > destaque (0) > Novidades (2) > Continuar (3).
    ' Ordem do canvas: menu > destaque > Continuar assistindo (3) > Novidades (2).
    if key = "down" then
        if m.focusArea = 3 then
            if m.continueItems.count() > 0 then m.focusArea = 2
        else if m.focusArea = 1 then
            if m.hero <> invalid then
                m.focusArea = 0
            else if m.resumeItems.count() > 0 then
                m.focusArea = 3
            else if m.continueItems.count() > 0 then
                m.focusArea = 2
            end if
        else if m.focusArea = 0 then
            if m.resumeItems.count() > 0 then
                m.focusArea = 3
            else if m.continueItems.count() > 0 then
                m.focusArea = 2
            end if
        end if
        updateFocusArea()
        return true
    end if
    if key = "up" then
        if m.focusArea = 2 and m.resumeItems.count() > 0 then
            m.focusArea = 3
        else if m.focusArea = 2 or m.focusArea = 3 then
            if m.hero <> invalid then
                m.focusArea = 0
            else
                m.focusArea = 1
            end if
        else if m.focusArea = 0 then
            m.focusArea = 1
        end if
        updateFocusArea()
        return true
    end if
    if m.focusArea = 0 then return handleHeroKey(key)
    if m.focusArea = 1 then return handleTileKey(key)
    return handleRailKey(key)
end function

function handleHeroKey(key as String) as Boolean
    if key = "right" and m.selectedAction = 0 then
        m.selectedAction = 1
        updateFocusArea()
    else if key = "left" and m.selectedAction = 1 then
        m.selectedAction = 0
        updateFocusArea()
    else if key = "OK" and m.hero <> invalid then
        if m.selectedAction = 0 then
            m.top.playRequested = m.hero
        else
            toggleHeroFavorite()
        end if
    end if
    return true
end function

function handleTileKey(key as String) as Boolean
    if key = "right" and m.tileIndex < m.tileDefs.count() - 1 then
        m.tileIndex = m.tileIndex + 1
        updateFocusArea()
    else if key = "left" and m.tileIndex > 0 then
        m.tileIndex = m.tileIndex - 1
        updateFocusArea()
    else if key = "OK" then
        section = m.tileDefs[m.tileIndex].section
        if section > 0 then m.top.sectionRequested = section
    end if
    return true
end function

function handleRailKey(key as String) as Boolean
    items = m.continueItems
    index = m.continueIndex
    offset = m.continueOffset
    if m.focusArea = 3 then
        items = m.resumeItems
        index = m.resumeIndex
        offset = m.resumeOffset
    end if
    if items = invalid or items.count() = 0 then return true
    oldOffset = offset
    if key = "right" and index < items.count() - 1 then index = index + 1
    if key = "left" and index > 0 then index = index - 1
    visibleCount = 8
    if m.focusArea = 3 then visibleCount = 5
    if index < offset then offset = index
    if index >= offset + visibleCount then offset = index - visibleCount + 1
    if m.focusArea = 3 then
        m.resumeIndex = index
        m.resumeOffset = offset
    else
        m.continueIndex = index
        m.continueOffset = offset
    end if
    if offset <> oldOffset then renderRails()
    if m.focusArea = 2 and (key = "left" or key = "right") then scheduleHeroFocus(items[index])
    if key = "OK" then
        if m.focusArea = 3 then
            resumeHomeItem(items[index])
        else
            m.top.selectedItem = items[index]
        end if
    end if
    updateFocusArea()
    return true
end function

sub resumeHomeItem(item as Object)
    saved = item.homeSaved
    if item.type <> "series" or saved = invalid or instr(1, safeTrim(saved.id), ":episode:") = 0 or m.xtream = invalid then
        m.top.playRequested = item
        return
    end if
    task = CreateObject("roSGNode", "SeriesService")
    task.apiUrl = m.xtream.host + "/player_api.php?username=" + m.xtream.userEscaped + "&password=" + m.xtream.passEscaped
    task.seriesBase = m.xtream.host + "/series/" + m.xtream.userEscaped + "/" + m.xtream.passEscaped + "/"
    task.seriesId = safeTrim(item.series_id)
    m.resumeItem = item
    m.resumeTask = task
    task.observeField("result", "onResumeSeriesResult")
    task.control = "RUN"
end sub

sub onResumeSeriesResult(event as Object)
    task = event.getRoSGNode()
    if not m.isActive or m.resumeTask = invalid then return
    if not task.isSameNode(m.resumeTask) then return
    result = task.result
    item = m.resumeItem
    saved = item.homeSaved
    candidate = invalid
    if result <> invalid and result.ok = true then
        for each season in result.seasons
            for each episode in result.episodes[season.key]
                id = item.id + ":episode:" + safeTrim(episode.number)
                if id = saved.id then
                    if candidate = invalid then candidate = episode
                    if safeTrim(saved.title) = item.title + " • " + episode.name then candidate = episode
                end if
            end for
        end for
    end if
    if candidate = invalid then
        m.top.selectedItem = item
        return
    end if
    resumed = {}
    resumed.Append(item)
    resumed.id = saved.id
    resumed.title = saved.title
    resumed.stream_url = candidate.stream_url
    m.top.playRequested = resumed
end sub

sub updateFocusArea()
    visible = m.isActive = true and m.showFocus <> false
    m.actionFocus.visible = visible and m.focusArea = 0 and m.selectedAction = 0
    if m.watchWidth = invalid then layoutActions()
    m.actionFocus.translation = [63, 422]
    m.actionFocus.width = m.watchWidth + 14
    listFocused = visible and m.focusArea = 0 and m.selectedAction = 1
    if listFocused then
        m.detailsButton.color = "0xEEF2F81A"
        m.detailsButton.borderColor = "0xEEF2F88C"
    else
        m.detailsButton.color = "0x00000000"
        m.detailsButton.borderColor = "0xEEF2F838"
    end if
    for index = 0 to m.tileBackgrounds.count() - 1
        focused = visible and m.focusArea = 1 and index = m.tileIndex
        active = m.tileDefs[index].section = 0
        m.tileRings[index].visible = focused
        if focused then
            m.tileBackgrounds[index].color = "0xEEF2F81A"
            m.tileIcons[index].blendColor = "0xEEF2F8FF"
            m.tileLabels[index].color = "0xEEF2F8FF"
        else if active then
            m.tileBackgrounds[index].color = "0x00000000"
            m.tileIcons[index].blendColor = "0xEEF2F8FF"
            m.tileLabels[index].color = "0xEEF2F8FF"
        else
            m.tileBackgrounds[index].color = "0x00000000"
            m.tileIcons[index].blendColor = "0xB8C1CEFF"
            m.tileLabels[index].color = "0xB8C1CEFF"
        end if
    end for
    frame = m.top.findNode("continueFocus")
    resumeFrame = m.top.findNode("resumeFocus")
    frame.visible = false
    resumeFrame.visible = false
    if visible and m.focusArea = 2 then
        m.continueGrid.jumpToItem = m.continueIndex - m.continueOffset
        placeFocusFrame(frame, m.continueGrid, m.continueIndex - m.continueOffset, 8, 196, 294, 23, 0)
    else if visible and m.focusArea = 3 then
        m.resumeGrid.jumpToItem = m.resumeIndex - m.resumeOffset
        placeFocusFrame(resumeFrame, m.resumeGrid, m.resumeIndex - m.resumeOffset, 5, 362, 203, 23, 0)
    end if
    ' Novidades abaixo de Continuar assistindo: a pagina sobe 404 px.
    if m.focusArea = 2 and m.resumeItems.count() > 0 then
        scrollPage(-404)
    else
        scrollPage(0)
    end if
end sub

sub renderRails()
    m.continueGrid.content = buildContentWindow(m.continueItems, 8, m.continueOffset)
    m.resumeGrid.content = buildContentWindow(m.resumeItems, 5, m.resumeOffset, true)
    m.resumeGroup.visible = m.resumeItems.count() > 0
    if m.resumeItems.count() > 0 then
        m.newsGroup.translation = [0, 404]
    else
        m.newsGroup.translation = [0, 0]
    end if
    m.resumeBars.removeChildrenIndex(m.resumeBars.getChildCount(), 0)
    for index = m.resumeOffset to minHome(m.resumeItems.count() - 1, m.resumeOffset + 4)
        item = m.resumeItems[index]
        x = 70 + (index - m.resumeOffset) * 385
        track = m.resumeBars.createChild("RoundRect")
        track.translation = [x, 596 + 203 + 12]
        track.width = 362
        track.height = 4
        track.radius = 3
        track.color = "0xEEF2F81F"
        progress = 0
        if item.homeProgress <> invalid then progress = item.homeProgress
        if progress > 0 then
            fill = m.resumeBars.createChild("RoundRect")
            fill.translation = track.translation
            fill.width = 4 + Int(358 * progress)
            fill.height = 4
            fill.radius = 3
            fill.color = "0xEEF2F8FF"
        end if
        title = m.resumeBars.createChild("Label")
        title.translation = [x, 596 + 203 + 28]
        title.width = 362
        title.height = 26
        title.font = appFont(20, "semibold")
        title.color = "0xEEF2F8FF"
        title.text = resumeTitleText(item)
        note = m.resumeBars.createChild("Label")
        note.translation = [x, 596 + 203 + 57]
        note.width = 362
        note.height = 24
        note.font = appFont(19, "regular")
        note.color = "0x8C97A8FF"
        note.text = resumeLeftText(item)
        i18nWalk(note, true)
    end for
end sub

function resumeTitleText(item as Object) as String
    saved = item.homeSaved
    if saved <> invalid and saved.title <> invalid and safeTrim(saved.title) <> "" then return safeTrim(saved.title)
    return safeTrim(item.title)
end function

' "N min restantes" (canvas), pelo progresso salvo.
function resumeLeftText(item as Object) as String
    saved = item.homeSaved
    if saved = invalid or saved.duration_seconds = invalid or saved.progress_seconds = invalid then return ""
    remaining = saved.duration_seconds - saved.progress_seconds
    if remaining <= 0 then return ""
    minutes = Int((remaining + 59) / 60)
    return minutes.ToStr() + " min restantes"
end function

function minHome(a as Integer, b as Integer) as Integer
    if a < b then return a
    return b
end function

sub refreshContinueWatching()
    state = loadLocalState()
    savedItems = []
    for each saved in state.continue_watching
        entry = { saved: saved, updated: safeTrim(saved.updated_at) }
        savedItems.push(entry)
    end for
    savedItems.SortBy("updated", "r")
    resolved = []
    seen = {}
    for each entry in savedItems
        saved = entry.saved
        id = safeTrim(saved.id)
        episodeAt = instr(1, id, ":episode:")
        if episodeAt > 0 then id = left(id, episodeAt - 1)
        for each item in m.catalogItems
            if item.id = id and item.type <> "live" and not seen.DoesExist(id) then
                copy = {}
                copy.Append(item)
                copy.homeSaved = saved
                copy.homeProgress = 0
                if saved.duration_seconds <> invalid and saved.progress_seconds <> invalid then
                    if saved.duration_seconds > 0 then copy.homeProgress = saved.progress_seconds / saved.duration_seconds
                end if
                if copy.homeProgress > 1 then copy.homeProgress = 1
                resolved.push(copy)
                seen[id] = true
                exit for
            end if
        end for
        if resolved.count() >= 30 then exit for
    end for
    m.resumeItems = resolved
    m.resumeIndex = minHome(m.resumeIndex, resolved.count() - 1)
    if m.resumeIndex < 0 then m.resumeIndex = 0
    m.resumeOffset = minHome(m.resumeOffset, m.resumeIndex)
    if resolved.count() = 0 and m.focusArea = 3 then m.focusArea = 2
    renderRails()
    updateFocusArea()
end sub

' ---------- Auxiliares (da versao anterior) ----------

function resolveLocalItems(savedItems as Object, catalogItems as Object) as Object
    resolved = []
    if savedItems = invalid or catalogItems = invalid then return resolved
    for each saved in savedItems
        if saved.id <> invalid then
            for each item in catalogItems
                if item.id = saved.id then
                    resolved.push(item)
                    exit for
                end if
            end for
        end if
    end for
    return resolved
end function

function buildContentWindow(items as Object, maximum as Integer, offset as Integer, wide = false as Boolean) as Object
    content = CreateObject("roSGNode", "ContentNode")
    if items = invalid or items.count() = 0 then return content
    lastIndex = offset + maximum - 1
    if lastIndex > items.count() - 1 then lastIndex = items.count() - 1
    for index = offset to lastIndex
        item = items[index]
        child = CreateObject("roSGNode", "ContentNode")
        child.title = item.title
        if wide and item.backdrop <> invalid and safeTrim(item.backdrop) <> "" and item.backdrop <> item.logo then
            child.hdPosterUrl = sizedImageFor(item.backdrop, "backdrop")
        else if item.logo <> invalid then
            child.hdPosterUrl = sizedImageFor(item.logo, "poster")
        end if
        content.appendChild(child)
    end for
    return content
end function

sub updateActionCopy()
    if m.hero = invalid then return
    state = loadLocalState()
    isFavorite = false
    for each item in state.favorites
        if item.id = m.hero.id then
            isFavorite = true
            exit for
        end if
    end for
    if isFavorite then
        m.detailsLabel.text = "Na Minha Lista"
    else
        m.detailsLabel.text = "Minha Lista"
    end if
    layoutActions()
end sub

sub toggleHeroFavorite()
    if m.hero = invalid then return
    state = loadLocalState()
    exists = false
    for each item in state.favorites
        if item.id = m.hero.id then
            exists = true
            exit for
        end if
    end for
    if exists then
        state.favorites = removeLocalItem(state.favorites, m.hero.id)
        m.heroMeta.text = m.hero.category + "  •  Removido da Minha Lista"
    else
        state.favorites = upsertLocalItem(state.favorites, m.hero)
        m.heroMeta.text = m.hero.category + "  •  Adicionado à Minha Lista"
    end if
    saveLocalState(state)
    updateActionCopy()
end sub

sub scrollPage(target as Integer)
    if m.pageOffset = target then return
    m.scrollAnimation.control = "stop"
    m.scrollInterpolator.keyValue = [[0.0, m.page.translation[1]], [0.0, target]]
    m.pageOffset = target
    m.scrollAnimation.control = "start"
end sub
