' Ajustes: menu principal e paginas (Controle parental e Categorias visiveis).

sub init()
    i18nAttach(m.top)
    ' Menu do canvas: Listas, Reproducao, Controle parental, Categorias visiveis, Idioma e Sobre.
    m.railKeys = ["lists", "playback", "connection", "parental", "visible", "language", "about"]
    m.railText = ["Listas", "Reprodução", "Smart Connection", "Controle parental", "Categorias visíveis", "Idioma", "Sobre o aplicativo"]
    m.railIcons = ["pkg:/images/icon_list.png", "pkg:/images/canvas/icon_play.png", "pkg:/images/icon_broadcast.png", "pkg:/images/icon_lock.png", "pkg:/images/icon_grid.png", "pkg:/images/icon_language.png", "pkg:/images/icon_info.png"]
    ' Idioma trocado: refaz valores e detalhes desta tela.
    m.global.observeField("language", "onSettingsLanguage")
    m.selected = 0
    m.zone = "rail"
    m.contentIndex = 0
    m.page = ""
    m.parentalPage = m.top.findNode("parentalPage")
    m.visiblePage = m.top.findNode("visiblePage")
    m.visiblePage.observeField("changed", "onVisibleCategoriesChanged")
    m.hub = m.top.findNode("hub")
    m.aboutPage = m.top.findNode("aboutPage")
    m.contentGroup = m.top.findNode("contentGroup")
    m.measure = m.top.findNode("measure")
    title = m.top.findNode("pageTitle")
    title.font = appFont(35, "bold")
    title.color = "0xEEF2F8FF"
    m.deviceInfo = m.top.findNode("deviceInfo")
    m.deviceInfo.font = appFont(20, "regular")
    m.deviceInfo.color = "0x7C8797FF"
    m.deviceInfo.text = "ELVANOQ Play " + appVersionText()
    footer = m.top.findNode("footerHint")
    footer.font = appFont(20, "regular")
    footer.color = "0x7C8797FF"
    m.railActive = m.top.findNode("railActive")
    m.railFocus = m.top.findNode("railFocus")
    m.railRing = m.top.findNode("railRing")
    m.railMark = m.top.findNode("railMark")
    m.railLabels = []
    m.railIconNodes = []
    m.fontRailOn = appFont(21, "semibold")
    m.fontRailOff = appFont(21, "medium")
    for index = 0 to 6
        label = m.top.findNode("railLabel" + index.ToStr())
        icon = m.top.findNode("railIcon" + index.ToStr())
        if index < m.railKeys.count() then
            label.text = m.railText[index]
            icon.uri = m.railIcons[index]
            m.railLabels.push(label)
            m.railIconNodes.push(icon)
        else
            label.visible = false
            icon.visible = false
        end if
    end for
    styleAboutPage()
    m.top.observeField("visible", "onVisibleChanged")
    renderHub()
end sub

sub styleAboutPage()
    styles = [["aboutBack", 20, "regular", "0x7C8797FF"], ["aboutApp", 22, "semibold", "0xEEF2F8FF"], ["aboutFor", 20, "regular", "0x8C97A8FF"], ["aboutVersion", 49, "bold", "0xEEF2F8FF"], ["aboutDate", 22, "regular", "0xA9B3C2FF"], ["aboutState", 20, "regular", "0xC5CDD9FF"], ["aboutButtonLabel", 20, "semibold", "0x080B11FF"], ["newsLabel", 20, "regular", "0x8C97A8FF"], ["newsTitle", 30, "semibold", "0xEEF2F8FF"], ["newsText", 22, "regular", "0xB8C1CEFF"], ["olderLabel", 20, "regular", "0x8C97A8FF"], ["factsLabel", 20, "regular", "0x8C97A8FF"], ["aboutPrivacy", 20, "regular", "0x8C97A8FF"]]
    for each style in styles
        label = m.top.findNode(style[0])
        label.font = appFont(style[1], style[2])
        label.color = style[3]
    end for
    history = appHistory()
    m.top.findNode("aboutVersion").text = "Versão " + appVersionText()
    m.top.findNode("aboutDate").text = "Lançada em dezembro de 2026"
    if history.count() > 0 then
        m.top.findNode("newsTitle").text = history[0][1]
        m.top.findNode("newsText").text = ""
        if history[0].count() > 2 then m.top.findNode("newsText").text = history[0][2]
    end if
    for index = 0 to 2
        versionLabel = m.top.findNode("olderVersion" + index.ToStr())
        textLabel = m.top.findNode("olderText" + index.ToStr())
        versionLabel.font = appFont(22, "semibold")
        versionLabel.color = "0xEEF2F8FF"
        textLabel.font = appFont(20, "regular")
        textLabel.color = "0xB8C1CEFF"
        if index + 1 < history.count() then
            versionLabel.text = history[index + 1][0]
            textLabel.text = history[index + 1][1]
        end if
    end for
    facts = [["Versão", appVersionText()], ["Aparelho", "Roku"], ["Distribuição", "Roku Store"], ["Suporte", "elvanoqplay.app"]]
    for index = 0 to 3
        key = m.top.findNode("factKey" + index.ToStr())
        value = m.top.findNode("factValue" + index.ToStr())
        key.font = appFont(20, "regular")
        key.color = "0x7C8797FF"
        key.text = facts[index][0]
        value.font = appFont(23, "semibold")
        value.color = "0xEEF2F8FF"
        if index = 3 then value.color = "0x7FB2FFFF"
        value.text = facts[index][1]
    end for
    m.top.findNode("aboutPrivacy").text = "Favoritos, progresso e preferências ficam só nesta TV. Usuário e senha da lista não aparecem na tela."
end sub

' Historico exibido em Sobre (o mesmo do CHANGELOG.md).
function appHistory() as Object
    return [
        ["1.1.23", "Canais abrem mais rápido e lista vencida é reconhecida.", "Prévia automática que vira tela cheia sem recarregar, tecla * de favoritar em destaque, troca de canal sem abrir cada toque, guia que acompanha o horário, prévia com o DNS seguro e TV ao Vivo mais leve em listas grandes."],
        ["1.1.22", "Canal abre quase na hora e identidade EP.", "O canal em foco já vai carregando; favoritos guardam todas as qualidades."],
        ["1.1.21", "Smart Connection e detalhes dos filmes.", "Área de conexão com seleção direta e restauração do DNS; mais formatos de duração e foco preservado ao voltar aos catálogos."],
        ["1.1.20", "Visual novo, o mesmo em todas as TVs.", "Início, TV ao Vivo, Player, Detalhes e Ajustes redesenhados: textos mais calmos e foco discreto."],
        ["1.1.19", "Player ao vivo: OK em Fonte abre a lista de qualidades, e o foco continua no botão depois da troca."],
        ["1.1.18", "DNS seguro: se a sua internet não encontrar o servidor da lista, a Roku descobre o endereço pelo Google, pela Cloudflare ou pelo Portal e conecta mesmo assim."],
        ["1.1.11", "Correção: o app não fecha mais depois de entrar em listas muito grandes."],
        ["1.1.10", "Novidades para você sem filmes repetidos: versões dublada e legendada aparecem uma vez só."],
        ["1.1.9", "Novidades para você igual ao Android: os filmes adicionados mais recentemente na lista inteira."],
        ["1.1.8", "Novo visual na TV: menu com ícones na Início, destaque que acompanha o título em foco, faixa do título acima da grade e player com relógio e capa na abertura."],
        ["1.1.7", "Canais que não abrem mostram o erro em vez de carregar sem fim, troca de formato mais rápida e Novidades para você com os lançamentos da lista."],
        ["1.1.6", "Avance e volte filmes com as setas na barra de tempo, mais rápido ao apertar seguido, e capas no tamanho certo para cada Roku."],
        ["1.1.5", "Tela inicial com duas fileiras: Novidades para você e Continuar assistindo."],
        ["1.1.4", "Favoritos e Continuar assistindo não se misturam mais entre versões HD/FHD do mesmo canal, aviso quando a categoria tem mais títulos que o carregado e busca mais confiável com acentos."],
        ["1.1.3", "Nova tela de ativação, busca de canais e categorias na TV ao Vivo, novo Voltar no player e app mais leve em aparelhos simples."],
        ["1.1.0", "Retomada automática quando o vídeo trava, formato do ao vivo lembrado por lista, rever programas, proteção automática de conteúdo adulto, categorias visíveis e novo visual de Ajustes."],
        ["1.0.1", "Ajustes para a Roku Store: deep links, memória baixa, ativação com teclado e caixas de diálogo padrão da Roku."]
    ]
end function

' Nome da versao (1.1.0) e numero de build lidos do manifest.
function appVersionText() as String
    info = CreateObject("roAppInfo")
    name = info.GetValue("version_name")
    if name <> "" then return name
    return info.GetValue("major_version") + "." + info.GetValue("minor_version") + ".0"
end function

function appBuildText() as String
    return CreateObject("roAppInfo").GetValue("build_version")
end function

sub onVisibleChanged()
    if m.top.visible then
        m.zone = "rail"
        renderHub()
    else
        closePage()
    end if
end sub

sub onCategoriesChanged()
    m.parentalPage.categories = m.top.categories
    renderHub()
end sub

sub onItemsChanged()
    m.parentalPage.items = m.top.items
end sub

sub onCategoryGroupsChanged()
    m.visiblePage.categoryGroups = m.top.categoryGroups
    renderHub()
end sub

sub onVisibleCategoriesChanged()
    m.top.hiddenChanged = true
end sub

sub renderHub()
    if m.railLabels = invalid then return
    for index = 0 to m.railLabels.count() - 1
        current = index = m.selected
        if current then
            m.railLabels[index].font = m.fontRailOn
            m.railLabels[index].color = "0xEEF2F8FF"
            m.railIconNodes[index].blendColor = "0xEEF2F8FF"
        else
            m.railLabels[index].font = m.fontRailOff
            m.railLabels[index].color = "0xB8C1CEFF"
            m.railIconNodes[index].blendColor = "0xB8C1CEFF"
        end if
    end for
    y = 140 + m.selected * 67
    m.railActive.translation = [64, y]
    m.railFocus.translation = [64, y]
    m.railRing.translation = [64, y]
    m.railMark.translation = [64, y + 16]
    railFocused = m.zone = "rail" and m.top.visible
    m.railFocus.visible = railFocused
    m.railRing.visible = railFocused
    m.railActive.visible = not railFocused
    m.railMark.visible = not railFocused
    renderContent()
end sub

' ---------- Conteudo de cada item ----------

function addLabel(text as String, x as Integer, y as Integer, w as Integer, h as Integer, size as Integer, weight as String, color as String) as Object
    label = m.contentGroup.createChild("Label")
    label.text = text
    label.translation = [x, y]
    label.width = w
    label.height = h
    label.font = appFont(size, weight)
    label.color = color
    label.vertAlign = "center"
    i18nWalk(label, true)
    return label
end function

function addBox(x as Integer, y as Integer, w as Integer, h as Integer, color as String, radius as Integer) as Object
    shape = m.contentGroup.createChild("RoundRect")
    shape.translation = [x, y]
    shape.width = w
    shape.height = h
    shape.radius = radius
    shape.color = color
    return shape
end function

function addLine(x as Integer, y as Integer, w as Integer) as Object
    divider = m.contentGroup.createChild("Rectangle")
    divider.translation = [x, y]
    divider.width = w
    divider.height = 1
    divider.color = "0xEEF2F81A"
    return divider
end function

function textWidth(text as String, size as Integer, weight as String) as Integer
    m.measure.font = appFont(size, weight)
    m.measure.text = text
    return Int(m.measure.boundingRect().width)
end function

' Botao claro (principal) ou em contorno; foco = contorno azul / claro.
sub addButton(text as String, x as Integer, y as Integer, light as Boolean, focused as Boolean)
    width = 29 + textWidth(text, 20, "semibold") + 29
    if focused and light then
        ring = addBox(x - 7, y - 7, width + 14, 75, "0x7FB2FFFF", 20)
        ring.stroke = 3
    end if
    if light then
        addBox(x, y, width, 61, "0xEEF2F8FF", 16)
        created = addLabel(text, x, y, width, 61, 20, "semibold", "0x080B11FF")
        created.horizAlign = "center"
    else
        frame = addBox(x, y, width, 61, "0x00000000", 16)
        if focused then
            frame.color = "0xEEF2F81A"
            frame.borderColor = "0xEEF2F88C"
        else
            frame.borderColor = "0xEEF2F838"
        end if
        created = addLabel(text, x, y, width, 61, 20, "medium", "0xEEF2F8FF")
        created.horizAlign = "center"
    end if
end sub

sub addSwitch(x as Integer, y as Integer, enabled as Boolean)
    color = "0x2A3240FF"
    if enabled then color = "0x2F7BFFFF"
    addBox(x, y, 58, 35, color, 16)
    knob = m.contentGroup.createChild("Poster")
    knob.uri = "pkg:/images/canvas/circle.png"
    knob.width = 27
    knob.height = 27
    if enabled then knob.translation = [x + 27, y + 4] else knob.translation = [x + 4, y + 4]
end sub

' Linha de opcao (Reproducao): titulo, dica e valor ou chave; foco com contorno claro.
sub addOptionRow(y as Integer, title as String, hint as String, value as String, switchOn as Integer, focused as Boolean)
    height = 75
    if hint <> "" then height = 96
    if focused then
        addBox(-20, y, 1189, height, "0xEEF2F814", 14)
        ring = addBox(-20, y, 1189, height, "0xEEF2F88C", 14)
        ring.stroke = 2
    end if
    if hint <> "" then
        addLabel(title, 0, y + 14, 860, 32, 23, "medium", "0xEEF2F8FF")
        addLabel(hint, 0, y + 50, 900, 30, 20, "regular", "0x8C97A8FF")
    else
        addLabel(title, 0, y, 860, height, 23, "medium", "0xEEF2F8FF")
    end if
    if switchOn >= 0 then
        addSwitch(1091, y + Int((height - 35) / 2), switchOn = 1)
    else
        valueLabel = addLabel(value, 800, y, 349, height, 22, "semibold", "0xEEF2F8FF")
        valueLabel.horizAlign = "right"
    end if
end sub

sub renderContent()
    m.contentGroup.removeChildrenIndex(m.contentGroup.getChildCount(), 0)
    key = m.railKeys[m.selected]
    inContent = m.zone = "content"
    if key = "lists" then
        renderListsContent(inContent)
    else if key = "playback" then
        addLabel("Reprodução", 0, 0, 1000, 44, 35, "bold", "0xEEF2F8FF")
        addLabel("Como o player se comporta em canais, filmes e séries", 0, 50, 1100, 28, 20, "regular", "0x8C97A8FF")
        addLabel("Reprodução", 0, 104, 600, 28, 20, "regular", "0x8C97A8FF")
        joinValue = 0
        if joinQualitiesEnabled() then joinValue = 1
        addOptionRow(140, "Formato ao vivo", "OK alterna entre Automático, HLS e TS", liveFormatLabel(liveFormatPreference()), -1, inContent and m.contentIndex = 0)
        created = addLine(0, 237, 1149)
        created.color = "0xEEF2F812"
        addOptionRow(238, "Juntar qualidades", "", "", joinValue, inContent and m.contentIndex = 1)
    else if key = "connection" then
        addLabel("Smart Connection", 0, 0, 1100, 44, 35, "bold", "0xEEF2F8FF")
        addLabel("Ajuda a encontrar o servidor sem alterar o DNS da TV.", 0, 50, 1100, 28, 20, "regular", "0x8C97A8FF")
        modes = ["auto", "google", "cloudflare", "off"]
        hints = ["Prioriza a conexão normal; usa alternativas se o DNS falhar.", "Usa Google como alternativa quando o DNS falhar.", "Usa Cloudflare como alternativa quando o DNS falhar.", "Usa apenas a resolução normal da TV."]
        for index = 0 to 3
            value = ""
            if dnsModePreference() = modes[index] then value = "Selecionado"
            addOptionRow(115 + index * 105, dnsModeLabel(modes[index]), hints[index], value, -1, inContent and m.contentIndex = index)
        end for
        addOptionRow(550, "Restaurar configurações padrão", "Limpa o cache DNS e retorna ao modo automático.", "", -1, inContent and m.contentIndex = 4)
        addLabel("A conexão com a lista continua saindo desta Roku.", 0, 675, 1100, 30, 20, "regular", "0x8C97A8FF")
    else if key = "parental" then
        renderSimpleContent("Controle parental", "Crie um PIN e escolha as categorias e títulos protegidos. Categorias adultas são protegidas automaticamente.", safeTrim(str(protectedCategoryTotal(m.top.categories))) + " categorias protegidas", "Abrir", inContent)
    else if key = "visible" then
        renderSimpleContent("Categorias visíveis", "Oculte categorias que você não usa em Ao vivo, Filmes e Séries. Ocultar não apaga nada da lista.", safeTrim(str(hiddenCategoryTotal())) + " categorias ocultas", "Abrir", inContent)
    else if key = "language" then
        renderSimpleContent("Idioma", "Muda os textos do app. O áudio e as legendas dos vídeos continuam os da sua lista.", metasLanguage(), "Escolher", inContent)
    else
        renderSimpleContent("Sobre o aplicativo", "ELVANOQ Play para Roku · build " + appBuildText(), "Versão " + appVersionText(), "Abrir", inContent)
    end if
end sub

sub renderSimpleContent(title as String, body as String, value as String, action as String, inContent as Boolean)
    addLabel(title, 0, 0, 1100, 44, 35, "bold", "0xEEF2F8FF")
    description = addLabel(body, 0, 56, 1000, 64, 20, "regular", "0x8C97A8FF")
    description.wrap = true
    description.maxLines = 2
    description.vertAlign = "top"
    addLabel(value, 0, 140, 1000, 32, 23, "semibold", "0xEEF2F8FF")
    addButton(action, 0, 200, true, inContent)
end sub

' Listas: "Lista em uso" (nome, origem, estado) e "Suas listas", como no canvas.
sub renderListsContent(inContent as Boolean)
    meta = playlistMetadataForSettings()
    name = "Lista"
    if meta.display_name <> invalid and safeTrim(meta.display_name) <> "" then name = safeTrim(meta.display_name)
    origin = "Recebida do Portal"
    if meta.server_code <> invalid and safeTrim(meta.server_code) <> "" then origin = "Código do servidor"
    kind = "Xtream"
    if meta.source_type <> invalid and lcase(safeTrim(meta.source_type)) = "m3u" then kind = "M3U"
    addLabel("Lista em uso", 0, 0, 600, 28, 20, "regular", "0x8C97A8FF")
    addBox(0, 52, 70, 70, "0x1A2333FF", 16)
    created = addLabel(UCase(left(name, 1)), 0, 52, 70, 70, 29, "bold", "0xEEF2F8FF")
    created.horizAlign = "center"
    addLabel(name, 90, 56, 500, 34, 26, "semibold", "0xEEF2F8FF")
    addLabel(origin + " · " + kind, 90, 92, 500, 28, 20, "regular", "0x8C97A8FF")
    addBox(0, 160, 10, 10, "0x5EE0A8FF", 4)
    addLabel("Ativa", 19, 150, 120, 30, 20, "regular", "0xEEF2F8FF")
    addButton("Sair da conta", 0, 212, true, inContent)
    addLine(690, 0, 590)
    addLabel("Suas listas", 690, 32, 590, 28, 20, "regular", "0x8C97A8FF")
    addLabel(name, 690, 78, 520, 32, 22, "semibold", "0xEEF2F8FF")
    addLabel("Em uso · " + origin, 690, 112, 520, 28, 20, "regular", "0x8C97A8FF")
    check = m.contentGroup.createChild("Poster")
    check.uri = "pkg:/images/icon_check.png"
    check.translation = [1250, 90]
    check.width = 28
    check.height = 28
    check.blendColor = "0x5EE0A8FF"
end sub

function playlistMetadataForSettings() as Object
    section = CreateObject("roRegistrySection", "ELVANOQPlay")
    raw = section.Read("playlist_metadata")
    if raw = invalid or raw = "" then return {}
    parsed = ParseJson(raw)
    if parsed = invalid or type(parsed) <> "roAssociativeArray" then return {}
    return parsed
end function

function contentCount() as Integer
    if m.railKeys[m.selected] = "playback" then return 2
    if m.railKeys[m.selected] = "connection" then return 5
    return 1
end function

function hiddenCategoryTotal() as Integer
    hidden = loadHiddenCategories()
    return hidden.live.count() + hidden.movies.count() + hidden.series.count()
end function

function handleKey(event as Object) as Boolean
    if event = invalid or event.press <> true then return false
    key = event.key
    if m.page = "parental" then
        if key = "back" then
            m.parentalPage.callFunc("cancelPinEntry")
            closePage()
            return true
        end if
        return isTrue(m.parentalPage.callFunc("handleKey", event))
    end if
    if m.page = "visible" then
        if key = "back" then
            closePage()
            return true
        end if
        return isTrue(m.visiblePage.callFunc("handleKey", event))
    end if
    if m.page = "about" then
        if key = "back" or key = "OK" then
            closePage()
            return true
        end if
        return true
    end if
    if m.zone = "content" then
        if key = "back" or key = "left" then
            m.zone = "rail"
            renderHub()
            return true
        end if
        if key = "down" and m.contentIndex < contentCount() - 1 then
            m.contentIndex = m.contentIndex + 1
            renderHub()
            return true
        end if
        if key = "up" and m.contentIndex > 0 then
            m.contentIndex = m.contentIndex - 1
            renderHub()
            return true
        end if
        if key = "OK" then
            activateContent()
            return true
        end if
        return key = "up" or key = "down" or key = "right"
    end if
    if key = "down" and m.selected < m.railKeys.count() - 1 then
        m.selected = m.selected + 1
        renderHub()
        return true
    end if
    if key = "up" and m.selected > 0 then
        m.selected = m.selected - 1
        renderHub()
        return true
    end if
    if key = "right" or key = "OK" then
        if m.railKeys[m.selected] = "about" and key = "OK" then
            openPage("about")
            return true
        end if
        m.zone = "content"
        m.contentIndex = 0
        renderHub()
        return true
    end if
    return false
end function

sub activateContent()
    key = m.railKeys[m.selected]
    if key = "lists" then
        activateRow("account")
    else if key = "playback" then
        actions = ["format", "join"]
        activateRow(actions[m.contentIndex])
    else if key = "connection" then
        modes = ["auto", "google", "cloudflare", "off", "auto"]
        if m.contentIndex = 4 or dnsModePreference() <> modes[m.contentIndex] then ElvDns_SetMode(modes[m.contentIndex])
        renderHub()
    else if key = "about" then
        openPage("about")
    else
        activateRow(key)
    end if
end sub

sub activateRow(key as String)
    if key = "language" then
        m.top.getScene().languageRequested = true
        return
    end if
    if key = "account" then
        m.top.accountRequested = true
        return
    end if
    if key = "parental" then
        openPage("parental")
    else if key = "visible" then
        openPage("visible")
    else if key = "join" then
        saveJoinQualities(not joinQualitiesEnabled())
        m.top.hiddenChanged = true
        renderHub()
    else if key = "format" then
        current = liveFormatPreference()
        nextValue = "auto"
        if current = "auto" then nextValue = "hls"
        if current = "hls" then nextValue = "ts"
        saveLiveFormatPreference(nextValue)
        renderHub()
    end if
end sub

sub openPage(page as String)
    m.page = page
    m.hub.visible = false
    m.parentalPage.visible = page = "parental"
    m.visiblePage.visible = page = "visible"
    m.aboutPage.visible = page = "about"
end sub

sub closePage()
    if m.page = "" then return
    m.page = ""
    m.parentalPage.visible = false
    m.visiblePage.visible = false
    m.aboutPage.visible = false
    m.hub.visible = true
    renderHub()
end sub

sub enterDigit(digit as String)
    if m.page = "parental" then m.parentalPage.callFunc("enterDigit", digit)
end sub

sub cancelPinEntry()
    if m.page = "parental" then m.parentalPage.callFunc("cancelPinEntry")
end sub

function isTrue(value as Dynamic) as Boolean
    t = type(value)
    if t = "roBoolean" or t = "Boolean" then return value
    return false
end function


function metasLanguage() as String
    preference = i18nPreference()
    if preference = "en" then return "English"
    if preference = "pt" then return "Português (Brasil)"
    return "Automático"
end function

sub onSettingsLanguage()
    renderHub()
end sub

' DNS seguro (redesign autoral): modo guardado em ElvDns/mode, igual ao ElvDns.brs.
' Automatico, Google, Cloudflare ou Desligado (como nas TVs web).
function dnsModePreference() as String
    value = ElvDns_Section().Read("mode")
    if value = "off" or value = "google" or value = "cloudflare" then return value
    return "auto"
end function

function dnsModeLabel(mode as String) as String
    if mode = "off" then return "Desligado"
    if mode = "google" then return "Google"
    if mode = "cloudflare" then return "Cloudflare"
    return "Automático"
end function
