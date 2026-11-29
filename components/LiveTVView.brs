sub init()
    i18nAttach(m.top)
    m.preview = m.top.findNode("preview")
    m.previewReleaseTimer = m.top.findNode("previewReleaseTimer")
    m.previewReleaseTimer.observeField("fire", "onPreviewReleased")
    m.pendingOpen = invalid
    m.channelFocus = m.top.findNode("channelFocus")
    m.categoryFocus = m.top.findNode("categoryFocus")
    m.previewTitle = m.top.findNode("previewTitle")
    m.previewHint = m.top.findNode("previewHint")
    m.epgNow = m.top.findNode("epgNow")
    m.epgNext = m.top.findNode("epgNext")
    m.archiveBadge = m.top.findNode("archiveBadge")
    m.archiveHint = m.top.findNode("archiveHint")
    m.archiveHint.font = appFont(20, "semibold")
    m.archiveHint.color = "0xEEF2F8FF"
    m.emptyState = m.top.findNode("emptyState")
    m.allChannels = []
    m.visibleChannels = []
    m.categories = ["Todas"]
    m.selectedIndex = 0
    m.channelOffset = 0
    m.selectedCategoryIndex = 0
    m.categoryOffset = 0
    m.focusColumn = "channels"
    m.localState = loadLocalState()
    m.epg = {}
    m.epgRequested = {}
    m.epgTimer = CreateObject("roSGNode", "Timer")
    m.epgTimer.duration = 0.7
    m.epgTimer.repeat = false
    m.epgTimer.observeField("fire", "onEpgTimer")
    m.preview.observeField("state", "onPreviewState")
    m.categoryLabels = []
    m.channelLabels = []
    m.channelLogos = []
    m.favHearts = []
    m.rows = 13
    ' Busca nas duas colunas (como no Android): o campo fica acima da primeira linha.
    m.categoryQuery = ""
    m.channelQuery = ""
    m.searchFocus = false
    m.allCategories = []
    m.allCategoryIds = []
    m.categoryChannels = []
    m.categorySearchBox = m.top.findNode("categorySearchBox")
    m.channelSearchBox = m.top.findNode("channelSearchBox")
    m.categorySearchText = m.top.findNode("categorySearchText")
    m.channelSearchText = m.top.findNode("channelSearchText")
    m.categorySearchText.font = appFont(22, "regular")
    m.channelSearchText.font = appFont(22, "regular")
    m.channelCount = m.top.findNode("channelCount")
    m.channelCount.font = appFont(18, "regular")
    m.channelCount.color = "0x8C97A8FF"
    for index = 1 to m.rows
        suffix = safeTrim(str(index))
        if len(suffix) < 2 then suffix = "0" + suffix
        m.categoryLabels.push(m.top.findNode("category" + suffix))
        m.channelLabels.push(m.top.findNode("channel" + suffix))
        m.channelLogos.push(m.top.findNode("channelLogo" + suffix))
        m.favHearts.push(m.top.findNode("favHeart" + suffix))
    end for
    for each label in m.categoryLabels
        label.font = appFont(22, "regular")
        label.color = "0x8C97A8FF"
    end for
    for each label in m.channelLabels
        label.font = appFont(22, "medium")
        label.color = "0xEEF2F8FF"
    end for
    ' "N fontes": qualidades do mesmo canal numa linha (ChannelGroups).
    m.sourceLabels = []
    for each label in m.channelLabels
        count = CreateObject("roSGNode", "Label")
        count.translation = [1060, label.translation[1]]
        count.width = 140
        count.height = 40
        count.horizAlign = "right"
        count.vertAlign = "center"
        count.font = appFont(18, "medium")
        count.color = "0x8C97A8FF"
        count.visible = false
        m.top.appendChild(count)
        i18nWalk(count, true)
        m.sourceLabels.push(count)
    end for
    m.top.findNode("title").font = appFont(40, "bold")
    m.top.findNode("title").color = "0xEEF2F8FF"
    m.top.findNode("subtitle").font = appFont(20, "regular")
    m.top.findNode("subtitle").color = "0x8C97A8FF"
    for each heading in ["categoriesTitle", "channelsTitle", "epgTitle"]
        m.top.findNode(heading).font = appFont(20, "medium")
        m.top.findNode(heading).color = "0x8C97A8FF"
    end for
    m.previewTitle.color = "0xEEF2F8FF"
    m.previewHint.color = "0x8C97A8FF"
    m.epgNow.color = "0xEEF2F8FF"
    m.epgNext.color = "0x8C97A8FF"
    m.previewTitle.font = appFont(26, "semibold")
    m.previewHint.font = appFont(20, "regular")
    m.epgNow.font = appFont(24, "medium")
    m.epgNext.font = appFont(20, "regular")
    m.emptyState.font = appFont(20, "regular")
    m.lazy = false
    m.isLoading = false
    m.loadError = ""
    m.categoryIds = []
    m.favoriteChannels = []
    m.loadingCategoryId = ""
    m.requestTimer = CreateObject("roSGNode", "Timer")
    m.requestTimer.duration = 0.35
    m.requestTimer.repeat = false
    m.requestTimer.observeField("fire", "requestCurrentCategory")
end sub

sub setEpg(entries as Object)
    if entries = invalid or type(entries) <> "roAssociativeArray" then return
    m.epg = entries
    updateSelection()
end sub

sub setCatalog(payload as Object)
    if payload = invalid or type(payload) <> "roAssociativeArray" then return
    m.localState = loadLocalState()
    if payload.lazy = true then
        setLazyCatalog(payload)
        return
    end if
    m.lazy = false
    m.allChannels = []
    for each item in payload.items
        if item.type = invalid or item.type = "live" then m.allChannels.push(item)
    end for
    m.allCategories = ["Todas", "Favoritos"]
    m.allCategoryIds = ["", ""]
    if payload.categories <> invalid then
        for each category in payload.categories
            if category <> invalid and category <> "" then
                m.allCategories.push(category)
                m.allCategoryIds.push(category)
            end if
        end for
    end if
    rebuildCategoryList()
    m.selectedCategoryIndex = 0
    m.categoryOffset = 0
    m.selectedIndex = 0
    m.channelOffset = 0
    applyCategory()
end sub

' Lista Xtream: categorias completas; os canais de cada uma chegam por setCategoryItems.
sub setLazyCatalog(payload as Object)
    m.favoriteChannels = []
    if payload.favorites <> invalid then m.favoriteChannels = payload.favorites
    categories = payload.liveCategories
    if categories = invalid then categories = []
    signature = categories.count().ToStr()
    if categories.count() > 0 then signature = signature + ":" + categories[0].id + ":" + categories[categories.count() - 1].id
    if m.lazy and m.lazySignature = signature then
        ' Secao reaberta: mantem a posicao; so atualiza Favoritos se estiver nela.
        if m.selectedCategoryIndex = 0 then applyCategory() else renderGuide()
        return
    end if
    m.lazy = true
    m.lazySignature = signature
    m.allCategories = ["Favoritos"]
    m.allCategoryIds = [""]
    for each category in categories
        m.allCategories.push(category.name)
        m.allCategoryIds.push(category.id)
    end for
    rebuildCategoryList()
    m.selectedCategoryIndex = 0
    if m.favoriteChannels.count() = 0 and m.categories.count() > 1 then m.selectedCategoryIndex = 1
    m.categoryOffset = 0
    m.selectedIndex = 0
    m.channelOffset = 0
    m.loadingCategoryId = ""
    applyCategory()
    requestCurrentCategory()
end sub

sub requestCurrentCategory()
    if not m.lazy or m.selectedCategoryIndex = 0 then return
    categoryId = m.categoryIds[m.selectedCategoryIndex]
    if m.loadingCategoryId = categoryId then return
    m.loadingCategoryId = categoryId
    m.top.categoryRequested = { id: categoryId, name: m.categories[m.selectedCategoryIndex] }
end sub

sub setCategoryItems(payload as Object)
    if not m.lazy or payload = invalid or payload.id = invalid then return
    if m.selectedCategoryIndex = 0 or payload.id <> m.categoryIds[m.selectedCategoryIndex] then return
    m.categoryChannels = []
    if payload.items <> invalid then m.categoryChannels = payload.items
    filterChannels()
    m.loadError = ""
    if payload.error <> invalid then m.loadError = payload.error
    m.selectedIndex = 0
    m.channelOffset = 0
    m.isLoading = false
    renderGuide()
end sub

sub applyCategory()
    if m.lazy then
        m.categoryChannels = []
        m.selectedIndex = 0
        m.channelOffset = 0
        m.loadError = ""
        if m.selectedCategoryIndex = 0 then
            m.isLoading = false
            for each channel in m.favoriteChannels
                if isFavorite(channel.id) then m.categoryChannels.push(channel)
            end for
        else
            m.isLoading = true
            m.loadingCategoryId = ""
            m.requestTimer.control = "stop"
            m.requestTimer.control = "start"
        end if
        filterChannels()
        renderGuide()
        return
    end if
    m.categoryChannels = []
    selectedCategory = m.categories[m.selectedCategoryIndex]
    for each channel in m.allChannels
        if selectedCategory = "Todas" or channel.category = selectedCategory then
            m.categoryChannels.push(channel)
        else if selectedCategory = "Favoritos" and isFavorite(channel.id) then
            m.categoryChannels.push(channel)
        end if
    end for
    filterChannels()
    m.selectedIndex = 0
    m.channelOffset = 0
    renderGuide()
end sub

sub renderGuide()
    renderSearchBoxes()
    for index = 0 to m.categoryLabels.count() - 1
        categoryIndex = m.categoryOffset + index
        if categoryIndex < m.categories.count() then
            m.categoryLabels[index].text = m.categories[categoryIndex]
            if categoryIndex = m.selectedCategoryIndex then
                m.categoryLabels[index].color = "0xEEF2F8FF"
            else
                m.categoryLabels[index].color = "0x8C97A8FF"
            end if
        else if m.categoryQuery <> "" and categoryIndex = m.categories.count() and categoryIndex <= specialCategoryCount() then
            m.categoryLabels[index].text = "Nenhuma categoria encontrada"
            m.categoryLabels[index].color = "0x7C8797FF"
        else
            m.categoryLabels[index].text = ""
        end if
    end for
    if m.visibleChannels.count() = 0 then
        m.emptyState.visible = true
        if m.lazy and m.isLoading = true then
            m.emptyState.text = "Carregando canais…"
        else if m.lazy and m.loadError <> invalid and m.loadError <> "" then
            m.emptyState.text = m.loadError
        else if m.channelQuery <> "" and m.categoryChannels.count() > 0 then
            m.emptyState.text = "Nenhum canal encontrado para """ + m.channelQuery + """ nesta categoria."
        else if m.categories.count() = 0 then
            m.emptyState.text = "Nenhuma categoria encontrada para """ + m.categoryQuery + """."
        else if m.categories[m.selectedCategoryIndex] = "Favoritos" then
            m.emptyState.text = "Nenhum favorito ainda. Aperte * em um canal para favoritar."
        else
            m.emptyState.text = "Nenhum canal nesta categoria."
        end if
        for each label in m.channelLabels
            label.text = ""
        end for
        for each logo in m.channelLogos
            logo.uri = ""
            logo.visible = false
        end for
        for each heart in m.favHearts
            heart.visible = false
        end for
        for each count in m.sourceLabels
            count.visible = false
        end for
        updateFocus()
        m.previewTitle.text = ""
        m.epgNow.text = ""
        m.epgNext.text = ""
        m.archiveBadge.visible = false
        m.archiveHint.visible = false
        return
    end if
    m.emptyState.visible = false
    for index = 0 to m.channelLabels.count() - 1
        itemIndex = m.channelOffset + index
        if itemIndex < m.visibleChannels.count() then
            channel = m.visibleChannels[itemIndex]
            ' Favorito: coracao na frente do nome (imagem; a fonte nao tem o simbolo).
            many = channel.sources <> invalid
            if many then
                m.channelLabels[index].text = channel.group_title
                m.channelLabels[index].width = 410
                m.sourceLabels[index].text = safeTrim(str(channel.sources.count())) + " fontes"
            else
                m.channelLabels[index].text = channel.title
                m.channelLabels[index].width = 560
            end if
            m.sourceLabels[index].visible = many
            m.channelLabels[index].color = "0xEEF2F8FF"
            m.favHearts[index].visible = isRowFavorite(channel)
            if channel.logo <> invalid and channel.logo <> "" then
                m.channelLogos[index].uri = channel.logo
                m.channelLogos[index].visible = true
            else
                m.channelLogos[index].uri = ""
                m.channelLogos[index].visible = false
            end if
        else
            m.channelLabels[index].text = ""
            m.channelLogos[index].uri = ""
            m.channelLogos[index].visible = false
            m.favHearts[index].visible = false
            m.sourceLabels[index].visible = false
        end if
    end for
    updateSelection()
end sub

sub moveChannel(delta as Integer)
    ' Campo de busca: para baixo volta a lista; para cima, a partir da primeira linha, sobe ao campo.
    if m.searchFocus then
        if delta > 0 then
            m.searchFocus = false
            updateFocus()
        end if
        return
    end if
    if delta < 0 and isFirstRow() then
        m.searchFocus = true
        updateFocus()
        return
    end if
    if m.focusColumn = "categories" then
        moveCategory(delta)
        return
    end if
    if m.visibleChannels.count() = 0 then return
    nextIndex = m.selectedIndex + delta
    if nextIndex < 0 then nextIndex = 0
    if nextIndex > m.visibleChannels.count() - 1 then nextIndex = m.visibleChannels.count() - 1
    m.selectedIndex = nextIndex
    if m.selectedIndex < m.channelOffset then
        m.channelOffset = m.selectedIndex
        renderGuide()
    else if m.selectedIndex >= m.channelOffset + m.rows then
        m.channelOffset = m.selectedIndex - (m.rows - 1)
        renderGuide()
    else
        updateSelection()
    end if
end sub

sub moveCategory(delta as Integer)
    if m.categories.count() = 0 then return
    nextIndex = m.selectedCategoryIndex + delta
    if nextIndex < 0 then nextIndex = 0
    if nextIndex > m.categories.count() - 1 then nextIndex = m.categories.count() - 1
    if nextIndex = m.selectedCategoryIndex then return
    m.selectedCategoryIndex = nextIndex
    if m.selectedCategoryIndex < m.categoryOffset then
        m.categoryOffset = m.selectedCategoryIndex
    else if m.selectedCategoryIndex >= m.categoryOffset + m.rows then
        m.categoryOffset = m.selectedCategoryIndex - (m.rows - 1)
    end if
    stopPreview()
    applyCategory()
end sub

sub moveFocus(column as String)
    if column <> "categories" and column <> "channels" then return
    m.focusColumn = column
    updateFocus()
end sub

sub activateRight()
    if m.focusColumn = "categories" then
        moveFocus("channels")
    else if not m.searchFocus then
        playSelected()
    end if
end sub

sub confirmSelection()
    if m.searchFocus then
        text = m.channelQuery
        if m.focusColumn = "categories" then text = m.categoryQuery
        m.top.searchRequested = { column: m.focusColumn, text: text }
        return
    end if
    if m.focusColumn = "categories" then
        moveFocus("channels")
    else
        openSelected()
    end if
end sub

sub updateFocus()
    renderSearchBoxes()
    m.categoryFocus.visible = m.focusColumn = "categories" and not m.searchFocus and m.categories.count() > 0
    m.channelFocus.visible = m.focusColumn = "channels" and not m.searchFocus and m.visibleChannels.count() > 0
    visibleCategoryIndex = m.selectedCategoryIndex - m.categoryOffset
    if visibleCategoryIndex < 0 then visibleCategoryIndex = 0
    if visibleCategoryIndex > m.rows - 1 then visibleCategoryIndex = m.rows - 1
    m.categoryFocus.translation = [76, 300 + (visibleCategoryIndex * 52)]
    if m.visibleChannels.count() > 0 then
        visibleIndex = m.selectedIndex - m.channelOffset
        if visibleIndex < 0 then visibleIndex = 0
        if visibleIndex > m.rows - 1 then visibleIndex = m.rows - 1
        m.channelFocus.translation = [546, 300 + (visibleIndex * 52)]
    end if
end sub

sub updateSelection()
    if m.visibleChannels.count() = 0 then return
    updateFocus()
    selected = m.visibleChannels[m.selectedIndex]
    if selected.group_title <> invalid then
        m.previewTitle.text = selected.group_title
    else
        m.previewTitle.text = selected.title
    end if
    favoriteHint = ""
    if isRowFavorite(selected) then favoriteHint = "  •  Favorito"
    m.previewHint.text = "→ prévia  •  OK tela cheia  •  * favorito" + favoriteHint
    hasArchive = channelHasArchive(selected)
    m.archiveBadge.visible = hasArchive
    m.archiveHint.visible = hasArchive
    epgId = epgKeyFor(selected)
    if epgId <> "" and m.epg[epgId] <> invalid and m.epg[epgId].count() > 0 then
        m.epgNow.text = "Agora: " + programmeLabel(m.epg[epgId][0])
        updateEpgProgress(m.epg[epgId][0])
        if m.epg[epgId].count() > 1 then
            m.epgNext.text = "A seguir: " + programmeLabel(m.epg[epgId][1])
        else
            m.epgNext.text = "A seguir: —"
        end if
    else if epgId <> "" and m.epg[epgId] <> invalid then
        m.epgNow.text = "Sem programação informada para este canal."
        m.top.findNode("epgProgress").width = 0
        m.epgNext.text = "A seguir: —"
    else
        m.epgNow.text = "Carregando guia…"
        m.top.findNode("epgProgress").width = 0
        m.epgNext.text = "A seguir: —"
        m.epgTimer.control = "stop"
        m.epgTimer.control = "start"
    end if
end sub

sub onEpgTimer()
    if m.visibleChannels = invalid or m.visibleChannels.count() = 0 then return
    selected = m.visibleChannels[m.selectedIndex]
    key = epgKeyFor(selected)
    if key = "" or m.epgRequested[key] = true then return
    if selected.stream_id = invalid or safeTrim(selected.stream_id) = "" then
        m.epgNow.text = "Guia indisponível para este canal."
        return
    end if
    m.epgRequested[key] = true
    task = CreateObject("roSGNode", "EpgService")
    task.streamUrl = selected.stream_url
    task.streamId = safeTrim(selected.stream_id)
    task.epgKey = key
    task.observeField("result", "onShortEpgResult")
    m.epgTasks = task
    task.control = "RUN"
end sub

sub onShortEpgResult(event as Object)
    task = event.getRoSGNode()
    result = task.result
    key = task.epgKey
    programmes = []
    if result <> invalid and result.ok = true and result.entries <> invalid and result.entries[key] <> invalid then programmes = result.entries[key]
    m.epg[key] = programmes
    update = {}
    update[key] = programmes
    m.top.epgUpdate = update
    if m.visibleChannels <> invalid and m.visibleChannels.count() > 0 then
        if epgKeyFor(m.visibleChannels[m.selectedIndex]) = key then updateSelection()
    end if
end sub

sub onPreviewState()
    state = m.preview.state
    if state = "error" then
        m.previewHint.text = "Prévia falhou (código " + safeTrim(str(m.preview.errorCode)) + "). OK para tentar em tela cheia."
    else if state = "buffering" then
        m.previewHint.text = "Carregando prévia…"
    end if
end sub

function programmeLabel(programme as Dynamic) as String
    if type(programme) = "roAssociativeArray" then
        label = programme.title
        if programme.start <> invalid and len(programme.start) >= 12 then
            label = mid(programme.start, 9, 2) + ":" + mid(programme.start, 11, 2) + "  •  " + label
        end if
        return label
    end if
    return programme
end function

sub playSelected()
    if m.visibleChannels.count() = 0 then return
    selected = m.visibleChannels[m.selectedIndex]
    if isParentallyBlockedItem(selected.category, selected.id) then
        m.previewHint.text = "Conteúdo protegido. Valide o PIN em Ajustes para continuar."
        return
    end if
    content = CreateObject("roSGNode", "ContentNode")
    previewUrl = preferredLiveUrl(selected.stream_url)
    content.url = previewUrl
    content.title = selected.title
    previewFormat = streamFormatForUrl(previewUrl)
    if previewFormat <> "" then content.streamFormat = previewFormat
    content.live = true
    m.preview.content = content
    m.preview.control = "play"
    m.previewHint.text = "Prévia em execução  •  OK para assistir em tela cheia"
end sub

sub openSelected()
    if m.visibleChannels.count() = 0 then return
    selected = m.visibleChannels[m.selectedIndex]
    if isParentallyBlockedItem(selected.category, selected.id) then
        m.previewHint.text = "Conteúdo protegido. Valide o PIN em Ajustes para continuar."
        return
    end if
    request = { item: selected, channels: m.visibleChannels, index: m.selectedIndex }
    hadPreview = (m.preview.content <> invalid)
    stopPreview()
    ' Com a previa tocando, o servidor ainda conta aquela conexao por um instante;
    ' em listas com 1 conexao o tela cheia ficava em "Carregando" (Samsung/LG 1.1.6).
    ' Espera a TV soltar a previa antes de abrir o canal.
    if not hadPreview then
        m.top.playRequested = request
        return
    end if
    if m.pendingOpen <> invalid then return
    m.pendingOpen = request
    m.previewHint.text = "Abrindo em tela cheia…"
    m.previewReleaseTimer.control = "start"
end sub

sub onPreviewReleased()
    request = m.pendingOpen
    m.pendingOpen = invalid
    if request = invalid or m.top.visible <> true then return
    m.top.playRequested = request
end sub

sub toggleFavorite()
    if m.searchFocus or m.visibleChannels.count() = 0 then return
    m.localState = loadLocalState()
    selected = m.visibleChannels[m.selectedIndex]
    ' Linha agrupada: favorita se alguma fonte for; desmarcar tira todas.
    if selected.sources <> invalid then
        if isRowFavorite(selected) then
            for each source in selected.sources
                if isFavorite(source.id) then
                    m.localState.favorites = removeLocalItem(m.localState.favorites, source.id)
                    if m.lazy then
                        kept = []
                        for each channel in m.favoriteChannels
                            if channel.id <> source.id then kept.push(channel)
                        end for
                        m.favoriteChannels = kept
                    end if
                end if
            end for
            saveLocalState(m.localState)
            renderGuide()
            return
        end if
        selected = selected.sources[0]
    end if
    if isFavorite(selected.id) then
        m.localState.favorites = removeLocalItem(m.localState.favorites, selected.id)
        if m.lazy then
            kept = []
            for each channel in m.favoriteChannels
                if channel.id <> selected.id then kept.push(channel)
            end for
            m.favoriteChannels = kept
        end if
    else
        if m.lazy then m.favoriteChannels.push(selected)
        favorite = {}
        favorite.Append(selected)
        favorite.kind = "live"
        m.localState.favorites = upsertLocalItem(m.localState.favorites, favorite)
    end if
    saveLocalState(m.localState)
    ' Na categoria Favoritos, remover um canal atualiza a lista.
    if m.categories[m.selectedCategoryIndex] = "Favoritos" then
        keepIndex = m.selectedIndex
        applyCategory()
        if m.visibleChannels.count() > 0 then
            if keepIndex > m.visibleChannels.count() - 1 then keepIndex = m.visibleChannels.count() - 1
            m.selectedIndex = keepIndex
            if m.selectedIndex >= m.channelOffset + m.rows then m.channelOffset = m.selectedIndex - (m.rows - 1)
            renderGuide()
        end if
        return
    end if
    renderGuide()
end sub

function isRowFavorite(row as Object) as Boolean
    if row.sources = invalid then return isFavorite(row.id)
    for each source in row.sources
        if isFavorite(source.id) then return true
    end for
    return false
end function

function isFavorite(itemId as String) as Boolean
    for each item in m.localState.favorites
        if item.id = itemId then return true
    end for
    return false
end function

' Para e descarrega a fonte: muitos Roku decodificam um video por vez.
sub stopPreview()
    m.preview.control = "stop"
    m.preview.content = invalid
end sub

function focusColumnName() as String
    if m.focusColumn = invalid then return "categories"
    return m.focusColumn
end function

' No campo de busca, "para cima" sai da TV ao Vivo (menu de secoes).
function isAtTop() as Boolean
    return m.searchFocus = true
end function

function isFirstRow() as Boolean
    if m.focusColumn = "categories" then return m.selectedCategoryIndex = invalid or m.selectedCategoryIndex <= 0
    return m.selectedIndex = invalid or m.selectedIndex <= 0
end function

' ---------- Busca de categorias e canais ----------

' Texto digitado no teclado da Roku (vazio limpa o filtro).
sub setSearchText(payload as Object)
    if payload = invalid or payload.column = invalid then return
    text = ""
    if payload.text <> invalid then text = safeTrim(payload.text)
    if payload.column = "categories" then
        if text = m.categoryQuery then return
        m.categoryQuery = text
        currentName = ""
        if m.categories.count() > 0 and m.selectedCategoryIndex < m.categories.count() then currentName = m.categories[m.selectedCategoryIndex]
        rebuildCategoryList()
        ' Mantem a categoria aberta se ela continua na lista; senao abre a primeira encontrada.
        index = -1
        for position = 0 to m.categories.count() - 1
            if m.categories[position] = currentName then index = position
        end for
        m.categoryOffset = 0
        if index >= 0 then
            m.selectedCategoryIndex = index
            if index >= m.rows then m.categoryOffset = index - (m.rows - 1)
            renderGuide()
        else if m.categories.count() > 0 then
            m.selectedCategoryIndex = firstMatchIndex()
            if m.selectedCategoryIndex >= m.rows then m.categoryOffset = m.selectedCategoryIndex - (m.rows - 1)
            stopPreview()
            applyCategory()
        else
            m.selectedCategoryIndex = 0
            m.categoryChannels = []
            m.visibleChannels = []
            renderGuide()
        end if
    else
        if text = m.channelQuery then return
        m.channelQuery = text
        filterChannels()
        m.selectedIndex = 0
        m.channelOffset = 0
        renderGuide()
    end if
end sub

' Monta a coluna de categorias a partir da lista completa e do filtro
' (Todas/Favoritos ficam sempre no topo).
sub rebuildCategoryList()
    m.categories = []
    m.categoryIds = []
    needle = lcase(m.categoryQuery)
    for position = 0 to m.allCategories.count() - 1
        name = m.allCategories[position]
        special = name = "Todas" or name = "Favoritos"
        if needle = "" or special or instr(1, lcase(name), needle) > 0 then
            m.categories.push(name)
            m.categoryIds.push(m.allCategoryIds[position])
        end if
    end for
end sub

function specialCategoryCount() as Integer
    total = 0
    for each name in m.categories
        if name = "Todas" or name = "Favoritos" then total = total + 1
    end for
    return total
end function

function firstMatchIndex() as Integer
    if m.categoryQuery = "" then return 0
    for position = 0 to m.categories.count() - 1
        name = m.categories[position]
        if name <> "Todas" and name <> "Favoritos" then return position
    end for
    return 0
end function

' Canais da categoria aberta filtrados pelo nome ou pelo programa atual.
sub filterChannels()
    if m.channelQuery = "" then
        m.visibleChannels = groupChannelRows(m.categoryChannels)
        return
    end if
    needle = lcase(m.channelQuery)
    found = []
    for each channel in m.categoryChannels
        matched = channel.title <> invalid and instr(1, lcase(channel.title), needle) > 0
        if not matched then
            key = epgKeyFor(channel)
            if key <> "" and m.epg[key] <> invalid and m.epg[key].count() > 0 then
                now = m.epg[key][0]
                if now.title <> invalid and instr(1, lcase(now.title), needle) > 0 then matched = true
            end if
        end if
        if matched then found.push(channel)
    end for
    m.visibleChannels = groupChannelRows(found)
end sub

sub renderSearchBoxes()
    if m.categorySearchBox = invalid then return
    styleSearchBox(m.categorySearchBox, m.categorySearchText, m.categoryQuery, "Pesquisar categoria", m.searchFocus and m.focusColumn = "categories")
    styleSearchBox(m.channelSearchBox, m.channelSearchText, m.channelQuery, "Pesquisar canais", m.searchFocus and m.focusColumn = "channels")
    total = m.visibleChannels.count()
    if m.channelQuery <> "" then
        m.channelCount.text = total.ToStr() + " de " + m.categoryChannels.count().ToStr()
    else if total > 0 then
        m.channelCount.text = total.ToStr() + " canais"
    else
        m.channelCount.text = ""
    end if
end sub

sub styleSearchBox(field as Object, label as Object, query as String, placeholder as String, focused as Boolean)
    if query <> "" then
        label.text = query
        label.color = "0xEEF2F8FF"
    else
        label.text = placeholder
        label.color = "0x7C8797FF"
    end if
    if focused then
        field.color = "0xEEF2F81A"
        field.borderColor = "0xEEF2F88C"
        if query = "" then label.color = "0xB8C1CEFF"
    else
        field.color = "0x080B11FF"
        field.borderColor = "0xEEF2F829"
    end if
end sub

' Barra de progresso do programa atual (largura total 640).
sub updateEpgProgress(programme as Dynamic)
    bar = m.top.findNode("epgProgress")
    bar.width = 0
    if type(programme) <> "roAssociativeArray" then return
    if programme.startSec = invalid or programme.stopSec = invalid then return
    total = programme.stopSec - programme.startSec
    if total <= 0 then return
    elapsed = serverNowSeconds() - programme.startSec
    if elapsed < 0 then elapsed = 0
    if elapsed > total then elapsed = total
    bar.width = int(556 * elapsed / total)
end sub

' Volta do player: seleciona o canal que estava tocando e retoma a previa nele.
sub returnToChannel(payload as Object)
    if payload = invalid or payload.id = invalid then return
    if m.visibleChannels = invalid then return
    for index = 0 to m.visibleChannels.count() - 1
        if channelRowHasId(m.visibleChannels[index], payload.id) then
            m.selectedIndex = index
            if index < m.channelOffset or index >= m.channelOffset + m.rows then
                m.channelOffset = index - int(m.rows / 2)
                if m.channelOffset < 0 then m.channelOffset = 0
            end if
            m.searchFocus = false
            m.focusColumn = "channels"
            renderGuide()
            playSelected()
            return
        end if
    end for
end sub

' Canal em destaque (para o "rever programas" aberto pelo AppShell).
function selectedChannel() as Object
    if m.visibleChannels = invalid or m.visibleChannels.count() = 0 then return invalid
    return m.visibleChannels[m.selectedIndex]
end function
