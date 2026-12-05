sub init()
    i18nAttach(m.top)
    ' A previa toca no Video do player (m.player), no quadro da previa.
    m.player = invalid
    m.previewUrl = ""
    m.previewReleaseTimer = m.top.findNode("previewReleaseTimer")
    m.previewReleaseTimer.observeField("fire", "onPreviewReleased")
    ' Prebuffer: foco parado num canal por 0,8 s -> o player ja conecta e
    ' bufferiza; no OK so da play (como a previa emprestada do Android).
    m.prebufferTimer = m.top.findNode("prebufferTimer")
    m.prebufferTimer.observeField("fire", "onPrebufferTimer")
    m.previewStartTimer = m.top.findNode("previewStartTimer")
    m.previewStartTimer.observeField("fire", "onPreviewStartTimer")
    m.prebufferId = ""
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
    rebuildFavoriteIds()
    ' Versao da lista visivel: a fila so vai de novo ao player quando ela muda.
    m.queueVersion = 0
    m.sentQueueVersion = -1
    m.channelsByCategory = {}
    m.epg = {}
    m.epgRequested = {}
    ' Tasks do guia em andamento (referencia guardada ate o resultado) e
    ' horario para tentar de novo um canal cujo guia falhou.
    m.epgTasks = {}
    m.epgRetryAt = {}
    m.epgTimer = CreateObject("roSGNode", "Timer")
    m.epgTimer.duration = 0.7
    m.epgTimer.repeat = false
    m.epgTimer.observeField("fire", "onEpgTimer")
    m.categoryLabels = []
    m.channelLabels = []
    m.channelLogos = []
    m.favHearts = []
    m.rows = 15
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
    m.categorySearchText.font = appFont(24, "regular")
    m.channelSearchText.font = appFont(24, "regular")
    m.channelCount = m.top.findNode("channelCount")
    m.channelCount.font = appFont(20, "regular")
    m.categoryTotals = invalid
    m.categoryTotalsSize = -1
    m.categoryRing = m.top.findNode("categoryRing")
    m.categoryMarker = m.top.findNode("categoryMarker")
    m.channelRing = m.top.findNode("channelRing")
    m.categoryCounts = []
    m.channelTiles = []
    m.channelInitials = []
    m.channelNumbers = []
    m.channelCount.color = "0x8C97A8FF"
    for index = 1 to m.rows
        suffix = safeTrim(str(index))
        if len(suffix) < 2 then suffix = "0" + suffix
        m.categoryLabels.push(m.top.findNode("category" + suffix))
        m.channelLabels.push(m.top.findNode("channel" + suffix))
        m.channelLogos.push(m.top.findNode("channelLogo" + suffix))
        m.favHearts.push(m.top.findNode("favHeart" + suffix))
        m.categoryCounts.push(m.top.findNode("categoryCount" + suffix))
        m.channelTiles.push(m.top.findNode("channelTile" + suffix))
        m.channelInitials.push(m.top.findNode("channelInitials" + suffix))
        m.channelNumbers.push(m.top.findNode("channelNumber" + suffix))
    end for
    for each label in m.categoryCounts
        label.font = appFont(16, "medium")
        label.color = "0x6B7585FF"
    end for
    for each label in m.channelInitials
        label.font = appFont(11, "bold")
        label.color = "0x0B1220FF"
    end for
    for each label in m.channelNumbers
        label.font = appFont(16, "regular")
        label.color = "0x8C97A8FF"
    end for
    ' Colunas mais largas e letra 18 (pedido de 29/11).
    m.categoryFontOn = appFont(18, "semibold")
    m.categoryFontOff = appFont(18, "regular")
    for each label in m.categoryLabels
        label.font = m.categoryFontOff
        label.color = "0xB8C1CEFF"
    end for
    ' Nomes longos em ate 2 linhas (antes cortavam com "...").
    for each label in m.channelLabels
        label.font = appFont(18, "semibold")
        label.color = "0xEEF2F8FF"
    end for
    ' "N fontes": qualidades do mesmo canal numa linha (ChannelGroups).
    m.sourceLabels = []
    for each label in m.channelLabels
        count = CreateObject("roSGNode", "Label")
        count.translation = [1036, label.translation[1] + 11]
        count.width = 92
        count.height = 26
        count.horizAlign = "right"
        count.vertAlign = "center"
        count.font = appFont(16, "regular")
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
    m.previewHint.color = "0x7C8797FF"
    m.epgNow.color = "0xB8C1CEFF"
    m.epgNext.color = "0x8C97A8FF"
    m.previewTitle.font = appFont(28, "bold")
    m.previewHint.font = appFont(20, "regular")
    ' Teclas OK e * em destaque embaixo da previa.
    m.keyHints = m.top.findNode("keyHints")
    m.okChipText = m.top.findNode("okChipText")
    m.okChipText.font = appFont(17, "bold")
    m.okChipText.color = "0xEEF2F8FF"
    m.okHintText = m.top.findNode("okHintText")
    m.okHintText.font = appFont(21, "regular")
    m.okHintText.color = "0xB8C1CEFF"
    m.favChip = m.top.findNode("favChip")
    m.favChipText = m.top.findNode("favChipText")
    m.favChipText.font = appFont(34, "bold")
    m.favChipText.color = "0xBFD7FFFF"
    m.favHintHeart = m.top.findNode("favHintHeart")
    m.favHintText = m.top.findNode("favHintText")
    m.favHintText.font = appFont(21, "semibold")
    m.favToastTimer = CreateObject("roSGNode", "Timer")
    m.favToastTimer.duration = 2.2
    m.favToastTimer.repeat = false
    m.favToastTimer.observeField("fire", "onFavToastTimer")
    m.favToast = false
    m.favToastText = ""
    m.epgNow.font = appFont(22, "regular")
    m.epgNext.font = appFont(20, "regular")
    m.previewMeta = m.top.findNode("previewMeta")
    m.previewMeta.font = appFont(20, "regular")
    m.previewMeta.color = "0x8C97A8FF"
    m.measure = m.top.findNode("measure")
    m.liveBadge = m.top.findNode("liveBadge")
    badgeText = m.top.findNode("liveBadgeText")
    badgeText.font = appFont(19, "bold")
    badgeText.color = "0xEEF2F8FF"
    m.epgStart = m.top.findNode("epgStart")
    m.epgEnd = m.top.findNode("epgEnd")
    for each label in [m.epgStart, m.epgEnd]
        label.font = appFont(20, "regular")
        label.color = "0x8C97A8FF"
    end for
    m.guideNow = m.top.findNode("guideNow")
    m.guideNowBar = m.top.findNode("guideNowBar")
    m.guideNowTag = m.top.findNode("guideNowTag")
    m.guideNowTag.font = appFont(18, "bold")
    m.guideNowTag.color = "0xFF5A5FFF"
    m.guideTimes = []
    m.guideNames = []
    m.guideLines = [invalid]
    for g = 0 to 3
        m.guideTimes.push(m.top.findNode("guideTime" + g.ToStr()))
        m.guideNames.push(m.top.findNode("guideName" + g.ToStr()))
        if g > 0 then m.guideLines.push(m.top.findNode("guideLine" + g.ToStr()))
        weight = "regular"
        if g = 0 then weight = "semibold"
        m.guideTimes[g].font = appFont(22, weight)
        m.guideNames[g].font = appFont(22, weight)
    end for
    m.clock = m.top.findNode("clock")
    m.clock.font = appFont(24, "semibold")
    m.clock.color = "0xEEF2F8FF"
    m.clockTimer = m.top.findNode("clockTimer")
    m.clockTimer.observeField("fire", "updateLiveClock")
    m.clockTimer.control = "start"
    updateLiveClock()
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
    rebuildFavoriteIds()
    if payload.lazy = true then
        setLazyCatalog(payload)
        return
    end if
    ' Lista M3U sem mudanca desde a ultima entrada: mantem categoria e canal
    ' (como nas listas Xtream) e so atualiza os favoritos.
    if payload.sameCatalog = true then
        if m.lazy <> true and m.categories.count() > m.selectedCategoryIndex and m.categories[m.selectedCategoryIndex] = "Favoritos" then
            applyCategory()
        else
            renderGuide()
            schedulePrebuffer()
        end if
        return
    end if
    if payload.items = invalid then payload.items = []
    m.lazy = false
    m.allChannels = []
    ' Canais por categoria montados uma vez: trocar de categoria nao percorre a lista inteira.
    m.channelsByCategory = {}
    m.channelsByCategory.SetModeCaseSensitive()
    for each item in payload.items
        if item.type = invalid or item.type = "live" then
            m.allChannels.push(item)
            key = ""
            if item.category <> invalid then key = item.category
            bucket = m.channelsByCategory[key]
            if bucket = invalid then
                bucket = []
                m.channelsByCategory[key] = bucket
            end if
            bucket.push(item)
        end if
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
        if m.selectedCategoryIndex = 0 then
            applyCategory()
        else
            renderGuide()
            schedulePrebuffer()
        end if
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
    schedulePrebuffer()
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
        schedulePrebuffer()
        return
    end if
    m.categoryChannels = []
    selectedCategory = ""
    if m.selectedCategoryIndex < m.categories.count() then selectedCategory = m.categories[m.selectedCategoryIndex]
    if selectedCategory = "Todas" then
        m.categoryChannels = m.allChannels
    else if selectedCategory = "Favoritos" then
        favoriteGroups = favoriteGroupKeys()
        for each channel in m.allChannels
            if isFavorite(channel.id) or favoriteGroups.DoesExist(channelGroupId(channel)) then m.categoryChannels.push(channel)
        end for
    else if m.channelsByCategory <> invalid and m.channelsByCategory.DoesExist(selectedCategory) then
        m.categoryChannels = m.channelsByCategory[selectedCategory]
    end if
    filterChannels()
    m.selectedIndex = 0
    m.channelOffset = 0
    renderGuide()
    schedulePrebuffer()
end sub

sub renderGuide()
    renderSearchBoxes()
    for index = 0 to m.categoryLabels.count() - 1
        categoryIndex = m.categoryOffset + index
        if categoryIndex < m.categories.count() then
            m.categoryLabels[index].text = m.categories[categoryIndex]
            m.categoryCounts[index].text = categoryCountText(categoryIndex)
            if categoryIndex = m.selectedCategoryIndex then
                m.categoryLabels[index].color = "0xEEF2F8FF"
                m.categoryLabels[index].font = m.categoryFontOn
            else
                m.categoryLabels[index].color = "0xB8C1CEFF"
                m.categoryLabels[index].font = m.categoryFontOff
            end if
        else if m.categoryQuery <> "" and categoryIndex = m.categories.count() and categoryIndex <= specialCategoryCount() then
            m.categoryLabels[index].text = "Nenhuma categoria encontrada"
            m.categoryLabels[index].color = "0x7C8797FF"
            m.categoryLabels[index].font = m.categoryFontOff
            m.categoryCounts[index].text = ""
        else
            m.categoryLabels[index].text = ""
            m.categoryCounts[index].text = ""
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
        for index = 0 to m.rows - 1
            m.channelNumbers[index].text = ""
            m.channelTiles[index].visible = false
            m.channelInitials[index].visible = false
        end for
        updateFocus()
        m.keyHints.visible = false
        m.previewTitle.text = ""
        m.previewMeta.text = ""
        m.liveBadge.visible = false
        m.epgNow.text = ""
        m.epgNext.text = ""
        clearGuideRows()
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
            name = channel.title
            if many then
                name = channel.group_title
                m.channelLabels[index].width = 438
                m.sourceLabels[index].text = safeTrim(str(channel.sources.count())) + " fontes"
            else
                m.channelLabels[index].width = 540
            end if
            m.channelLabels[index].text = name
            m.sourceLabels[index].visible = many
            m.channelLabels[index].color = "0xEEF2F8FF"
            m.channelNumbers[index].text = (itemIndex + 1).ToStr()
            ' Canvas: coracao cheio nos favoritos e so o contorno nos demais.
            m.favHearts[index].visible = true
            if isRowFavorite(channel) then
                m.favHearts[index].uri = "pkg:/images/canvas/icon_heart_white.png"
                m.favHearts[index].blendColor = "0xFF5A5FFF"
            else
                m.favHearts[index].uri = "pkg:/images/canvas/icon_heart_outline.png"
                m.favHearts[index].blendColor = "0x8C97A8FF"
            end if
            if channel.logo <> invalid and channel.logo <> "" then
                m.channelLogos[index].uri = channel.logo
                m.channelLogos[index].visible = true
                m.channelTiles[index].visible = false
                m.channelInitials[index].visible = false
            else
                m.channelLogos[index].uri = ""
                m.channelLogos[index].visible = false
                ' Sem logo: quadrado claro com as iniciais.
                m.channelTiles[index].visible = true
                m.channelInitials[index].text = channelInitialsText(name)
                m.channelInitials[index].visible = true
            end if
        else
            m.channelLabels[index].text = ""
            m.channelLogos[index].uri = ""
            m.channelLogos[index].visible = false
            m.favHearts[index].visible = false
            m.sourceLabels[index].visible = false
            m.channelNumbers[index].text = ""
            m.channelTiles[index].visible = false
            m.channelInitials[index].visible = false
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
    ' Saiu do canal da previa: solta a conexao ja, para o servidor liberar
    ' antes da proxima previa (listas de 1 tela recusavam o canal seguinte).
    if nextIndex <> m.selectedIndex then
        m.favToast = false
        cancelPrebuffer()
        if m.previewUrl <> "" then stopPreview()
    end if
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
    schedulePrebuffer()
end sub

sub schedulePrebuffer()
    m.prebufferTimer.control = "stop"
    if m.focusColumn <> "channels" or m.searchFocus then return
    m.prebufferTimer.control = "start"
end sub

' Previa automatica (como no Android): com o foco parado ~0,8 s num canal, a
' previa ja comeca a tocar no quadro, sem apertar ->. Como e o mesmo video da
' tela cheia, no OK ele so cresce (substitui o prebuffer escondido).
sub onPrebufferTimer()
    if m.top.visible <> true or m.focusColumn <> "channels" or m.searchFocus then return
    if m.visibleChannels.count() = 0 then return
    ' Player em tela cheia (ou rever programa) por cima da lista: nada a fazer.
    if m.player <> invalid and m.player.visible = true and m.player.previewActive <> true then return
    selected = m.visibleChannels[m.selectedIndex]
    ' Previa ja tocando neste canal (ou numa fonte dele): mantem.
    if rowItemForUrl(selected, m.previewUrl) <> invalid then return
    if selected.stream_url = invalid or selected.stream_url = "" then return
    if isParentallyBlockedItem(selected.category, selected.id) then return
    startPreview(selected)
end sub

sub cancelPrebuffer()
    m.prebufferTimer.control = "stop"
    if m.prebufferId = "" then return
    m.prebufferId = ""
    m.top.prebufferRequest = ""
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
    cancelPrebuffer()
    applyCategory()
end sub

sub moveFocus(column as String)
    if column <> "categories" and column <> "channels" then return
    m.focusColumn = column
    updateFocus()
    if column = "channels" then schedulePrebuffer()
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
    m.categoryRing.visible = m.categoryFocus.visible
    ' Canal selecionado sempre com fundo; o contorno so quando a coluna tem o foco.
    m.channelFocus.visible = m.visibleChannels.count() > 0
    m.channelRing.visible = m.focusColumn = "channels" and not m.searchFocus and m.visibleChannels.count() > 0
    visibleCategoryIndex = m.selectedCategoryIndex - m.categoryOffset
    m.categoryMarker.visible = visibleCategoryIndex >= 0 and visibleCategoryIndex < m.rows and m.selectedCategoryIndex < m.categories.count() and not m.categoryFocus.visible
    if visibleCategoryIndex < 0 then visibleCategoryIndex = 0
    if visibleCategoryIndex > m.rows - 1 then visibleCategoryIndex = m.rows - 1
    m.categoryFocus.translation = [64, 177 + (visibleCategoryIndex * 52)]
    m.categoryRing.translation = m.categoryFocus.translation
    m.categoryMarker.translation = [64, 190 + (visibleCategoryIndex * 52)]
    if m.visibleChannels.count() > 0 then
        visibleIndex = m.selectedIndex - m.channelOffset
        if visibleIndex < 0 then visibleIndex = 0
        if visibleIndex > m.rows - 1 then visibleIndex = m.rows - 1
        m.channelFocus.translation = [476, 177 + (visibleIndex * 56)]
        m.channelRing.translation = m.channelFocus.translation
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
    m.liveBadge.visible = true
    placePreviewMeta(selected)
    m.previewHint.text = ""
    renderKeyHints(selected)
    hasArchive = channelHasArchive(selected)
    m.archiveBadge.visible = hasArchive
    m.archiveHint.visible = hasArchive
    epgId = epgKeyFor(selected)
    refreshEpgEntry(epgId)
    if epgId <> "" and m.epg[epgId] <> invalid and m.epg[epgId].count() > 0 then
        m.epgNow.text = "Agora: " + programmeLabel(m.epg[epgId][0])
        updateEpgProgress(m.epg[epgId][0])
        renderGuideRows(m.epg[epgId])
        if m.epg[epgId].count() > 1 then
            m.epgNext.text = "A seguir: " + programmeLabel(m.epg[epgId][1])
        else
            m.epgNext.text = "A seguir: —"
        end if
    else if epgId <> "" and m.epg[epgId] <> invalid then
        m.epgNow.text = "Sem programação informada para este canal."
        m.top.findNode("epgProgress").width = 0
        m.epgNext.text = "A seguir: —"
        clearGuideRows()
    else
        m.epgNow.text = "Carregando guia…"
        m.top.findNode("epgProgress").width = 0
        m.epgNext.text = "A seguir: —"
        clearGuideRows()
        m.epgTimer.control = "stop"
        m.epgTimer.control = "start"
    end if
end sub

' Guia ja baixado do canal: tira os programas que acabaram e, quando sobra
' pouco (ou o pedido anterior falhou ha mais de 2 min), pede de novo.
sub refreshEpgEntry(key as String)
    if key = "" or m.epg[key] = invalid then return
    if m.epgTasks.DoesExist(key) then return
    ' Guia por canal (get_short_epg) pode ser pedido de novo; o XMLTV completo so e podado.
    fetched = (m.epgRequested[key] = true)
    list = m.epg[key]
    retryAt = invalid
    if fetched then retryAt = m.epgRetryAt[key]
    if retryAt <> invalid then
        if serverNowSeconds() < retryAt then return
        m.epgRetryAt.Delete(key)
        m.epg.Delete(key)
        m.epgRequested[key] = false
        return
    end if
    if list.count() = 0 then return
    current = liveProgrammesNow(list)
    if current.count() = list.count() then return
    m.epg[key] = current
    if fetched and current.count() < 2 then
        ' Mostra o que restou e busca a programacao seguinte.
        m.epgRequested[key] = false
        if current.count() = 0 then m.epg.Delete(key)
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
    ' Uma referencia por canal ate o resultado: antes so a ultima ficava guardada
    ' e o guia de um canal anterior podia nunca chegar ("Carregando guia..." fixo).
    m.epgTasks[key] = task
    task.control = "RUN"
end sub

sub onShortEpgResult(event as Object)
    task = event.getRoSGNode()
    result = task.result
    key = task.epgKey
    m.epgTasks.Delete(key)
    programmes = []
    if result <> invalid and result.ok = true and result.entries <> invalid and result.entries[key] <> invalid then
        programmes = result.entries[key]
        m.epgRetryAt.Delete(key)
    else
        ' Falha (rede ou servidor): tenta de novo daqui a 2 min, nao para sempre "sem guia".
        m.epgRetryAt[key] = serverNowSeconds() + 120
    end if
    m.epg[key] = programmes
    update = {}
    update[key] = programmes
    m.top.epgUpdate = update
    if m.visibleChannels <> invalid and m.visibleChannels.count() > 0 then
        if epgKeyFor(m.visibleChannels[m.selectedIndex]) = key then updateSelection()
    end if
end sub

' "[OK] Tela cheia   [*] ♡ Favoritar este canal" (ou "Tirar dos favoritos").
' Depois do *, o texto confirma por 2 s o que aconteceu.
sub renderKeyHints(selected as Dynamic)
    if selected = invalid then
        m.keyHints.visible = false
        return
    end if
    m.keyHints.visible = true
    m.okHintText.text = "Tela cheia"
    m.measure.font = m.okHintText.font
    m.measure.text = m.okHintText.text
    favX = 68 + Int(m.measure.boundingRect().width) + 34
    m.favChip.translation = [favX, 0]
    m.favChipText.translation = [favX, 4]
    m.favHintHeart.translation = [favX + 52, 10]
    m.favHintText.translation = [favX + 82, 0]
    m.favHintText.width = 626 - favX - 82
    favorite = isRowFavorite(selected)
    if favorite then
        m.favHintHeart.uri = "pkg:/images/canvas/icon_heart_white.png"
        m.favHintHeart.blendColor = "0xFF5A5FFF"
    else
        m.favHintHeart.uri = "pkg:/images/canvas/icon_heart_outline.png"
        m.favHintHeart.blendColor = "0xEEF2F8FF"
    end if
    if m.favToast then
        m.favHintText.text = m.favToastText
        m.favHintText.color = "0x7FB2FFFF"
    else
        if favorite then m.favHintText.text = "Tirar dos favoritos" else m.favHintText.text = "Favoritar este canal"
        m.favHintText.color = "0xEEF2F8FF"
    end if
end sub

' Confirmacao do * (o texto aparece no lugar da dica por 2 s).
sub startFavoriteToast(added as Boolean)
    m.favToast = true
    if added then m.favToastText = "Adicionado aos favoritos" else m.favToastText = "Removido dos favoritos"
    m.favToastTimer.control = "stop"
    m.favToastTimer.control = "start"
end sub

sub onFavToastTimer()
    m.favToast = false
    if m.visibleChannels.count() > 0 and m.selectedIndex < m.visibleChannels.count() then renderKeyHints(m.visibleChannels[m.selectedIndex])
end sub

sub onPlayerSet()
    m.player = m.top.player
    if m.player <> invalid then m.player.observeField("previewState", "onPreviewState")
end sub

sub onPreviewState()
    if m.player = invalid then return
    state = m.player.previewState
    if state = "stopped" then
        ' Virou tela cheia ou foi parada pelo app.
        m.previewUrl = ""
        return
    end if
    if m.previewUrl = "" then return
    if left(state, 6) = "error:" then
        m.previewHint.text = "Prévia falhou (código " + mid(state, 7) + "). OK para tentar em tela cheia."
    else if state = "buffering" then
        m.previewHint.text = "Carregando prévia…"
    else if state = "playing" then
        m.previewHint.text = ""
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
    ' A previa usa o mesmo Video do prebuffer: o player aproveita a conexao ja
    ' aberta deste canal (sem soltar e esperar o servidor).
    m.prebufferTimer.control = "stop"
    m.prebufferId = ""
    startPreview(selected)
end sub

sub onPreviewStartTimer()
    if m.top.visible <> true or m.visibleChannels.count() = 0 then return
    startPreview(m.visibleChannels[m.selectedIndex])
end sub

function freeConnections() as Integer
    value = CreateObject("roRegistrySection", "ELVANOQPlay").Read("free_connections")
    if value = "" then return 0
    return value.ToInt()
end function

sub startPreview(selected as Object)
    if m.player = invalid or selected = invalid or selected.stream_url = invalid or selected.stream_url = "" then return
    ' O player monta o conteudo (formato lembrado e DNS seguro, como na tela cheia).
    m.previewUrl = selected.stream_url
    m.player.previewUrl = selected.stream_url
    m.previewHint.text = "Carregando prévia…"
end sub

sub openSelected()
    if m.visibleChannels.count() = 0 then return
    selected = m.visibleChannels[m.selectedIndex]
    if isParentallyBlockedItem(selected.category, selected.id) then
        m.previewHint.text = "Conteúdo protegido. Valide o PIN em Ajustes para continuar."
        return
    end if
    ' A fila (milhares de canais em "Todas") era copiada 3 a 4 vezes a cada OK
    ' antes de o canal comecar a abrir. Agora so vai quando a lista mudou.
    if m.sentQueueVersion <> m.queueVersion then
        m.top.channelQueue = m.visibleChannels
        m.sentQueueVersion = m.queueVersion
    end if
    request = { item: selected, index: m.selectedIndex, queueKey: m.queueVersion }
    ' Previa deste mesmo canal tocando: o player so amplia o video (sem nova
    ' conexao e sem a espera de 1,2 s das listas de 1 tela).
    previewItem = rowItemForUrl(selected, m.previewUrl)
    if previewItem <> invalid then
        ' Linha agrupada: abre a fonte que a previa ja esta tocando.
        request.item = previewItem
        m.previewUrl = ""
        m.prebufferTimer.control = "stop"
        m.prebufferId = ""
        m.top.playRequested = request
        return
    end if
    hadPreview = (m.previewUrl <> "")
    stopPreview()
    waitMs = 0
    if hadPreview then
        waitMs = 1200
    else if m.previewStopped = true and m.previewStopClock <> invalid then
        ' Previa de outro canal solta ha pouco (o foco acabou de mudar).
        waitMs = 1200 - m.previewStopClock.TotalMilliseconds()
    end if
    ' Com 2 ou mais conexoes livres na lista, previa e tela cheia cabem juntas:
    ' abre na hora, sem a espera de 1,2 s (listas de 1 tela continuam esperando).
    if freeConnections() >= 2 then waitMs = 0
    hadPreview = waitMs > 100
    ' O player ja esta com este canal no buffer: o prebuffer segue para o OK.
    m.prebufferTimer.control = "stop"
    m.prebufferId = ""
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
    m.previewReleaseTimer.duration = waitMs / 1000
    m.previewReleaseTimer.control = "start"
end sub

' A linha (ou uma das fontes dela) com esta URL, ou invalid.
function rowItemForUrl(row as Dynamic, url as String) as Dynamic
    if row = invalid or url = "" then return invalid
    if row.stream_url <> invalid and row.stream_url = url then return row
    if row.sources = invalid then return invalid
    for each source in row.sources
        if source.stream_url <> invalid and source.stream_url = url then return source
    end for
    return invalid
end function

sub onPreviewReleased()
    request = m.pendingOpen
    m.pendingOpen = invalid
    if request = invalid or m.top.visible <> true then return
    m.top.playRequested = request
end sub

sub toggleFavorite()
    if m.searchFocus or m.visibleChannels.count() = 0 then return
    m.localState = loadLocalState()
    rebuildFavoriteIds()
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
            rebuildFavoriteIds()
            startFavoriteToast(false)
            renderGuide()
            return
        end if
        ' Salva todas as qualidades: nos Favoritos o canal continua agrupado
        ' e o player mostra a troca de qualidade.
        for each source in selected.sources
            if m.lazy then m.favoriteChannels.push(source)
            favorite = {}
            favorite.Append(source)
            favorite.kind = "live"
            m.localState.favorites = upsertLocalItem(m.localState.favorites, favorite)
        end for
        saveLocalState(m.localState)
        rebuildFavoriteIds()
        startFavoriteToast(true)
        renderGuide()
        return
    end if
    added = not isFavorite(selected.id)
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
    rebuildFavoriteIds()
    startFavoriteToast(added)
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

' Favoritos salvos antes da 1.1.22 guardavam so a primeira qualidade (FHD).
' Com "Juntar qualidades" ligado, as outras fontes do mesmo canal (mesma
' categoria e mesmo nome sem a qualidade) entram junto nos Favoritos.
function favoriteGroupKeys() as Object
    keys = {}
    if not joinQualitiesEnabled() then return keys
    for each channel in m.allChannels
        if isFavorite(channel.id) then
            groupId = channelGroupId(channel)
            if groupId <> "" then keys[groupId] = true
        end if
    end for
    return keys
end function

function channelGroupId(channel as Object) as String
    key = channel.gk
    if key = invalid then
        key = channelGroupKey(channel.title)
        channel.gk = key
    end if
    if key = "" then return ""
    return safeTrim(channel.category) + "|" + key
end function

function isRowFavorite(row as Object) as Boolean
    if row.sources = invalid then return isFavorite(row.id)
    for each source in row.sources
        if isFavorite(source.id) then return true
    end for
    return false
end function

' Ids dos favoritos num assocarray: isFavorite era uma volta na lista inteira
' por canal (Favoritos de uma lista M3U grande = canais x favoritos comparacoes).
sub rebuildFavoriteIds()
    m.favoriteIds = {}
    m.favoriteIds.SetModeCaseSensitive()
    if m.localState = invalid or m.localState.favorites = invalid then return
    for each item in m.localState.favorites
        if item.id <> invalid then m.favoriteIds[item.id] = true
    end for
end sub

function isFavorite(itemId as Dynamic) as Boolean
    if itemId = invalid or m.favoriteIds = invalid then return false
    return m.favoriteIds.DoesExist(itemId)
end function

' Para e descarrega a fonte: muitos Roku decodificam um video por vez.
sub stopPreview()
    m.prebufferTimer.control = "stop"
    ' Marca quando a previa foi solta: OK logo depois, em lista de 1 tela, espera
    ' o resto dos 1,2 s para o servidor liberar a conexao.
    if m.previewUrl <> "" then
        if m.previewStopClock = invalid then m.previewStopClock = CreateObject("roTimespan")
        m.previewStopClock.Mark()
        m.previewStopped = true
    end if
    m.previewUrl = ""
    ' O player so para se estiver em modo previa (a tela cheia nao e afetada).
    if m.player <> invalid then m.player.previewUrl = ""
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
            m.queueVersion = m.queueVersion + 1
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
    m.queueVersion = m.queueVersion + 1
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
    styleSearchBox(m.channelSearchBox, m.channelSearchText, m.channelQuery, "Buscar canal ou número", m.searchFocus and m.focusColumn = "channels")
    total = m.visibleChannels.count()
    if m.channelQuery <> "" then
        m.channelCount.text = total.ToStr() + " de " + m.categoryChannels.count().ToStr()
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
        field.color = "0x10151FFF"
        field.borderColor = "0xEEF2F81A"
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
    bar.width = int(446 * elapsed / total)
end sub

' ---------- Canvas: relogio, total da categoria, iniciais, meta e guia ----------

sub updateLiveClock()
    m.clock.text = clockText(CreateObject("roDateTime").AsSeconds())
end sub

function clockText(seconds as Dynamic) as String
    if seconds = invalid or seconds <= 0 then return ""
    moment = CreateObject("roDateTime")
    moment.FromSeconds(seconds)
    moment.ToLocalTime()
    hours = moment.GetHours()
    minutes = moment.GetMinutes()
    text = hours.ToStr() + ":"
    if hours < 10 then text = "0" + text
    if minutes < 10 then text = text + "0"
    return text + minutes.ToStr()
end function

' Total ao lado da categoria; nas listas Xtream (canais por categoria) so Favoritos.
function categoryCountText(categoryIndex as Integer) as String
    name = m.categories[categoryIndex]
    if name = "Favoritos" then
        total = 0
        if m.localState <> invalid and m.localState.favorites <> invalid then
            for each saved in m.localState.favorites
                if saved.type = "live" then total = total + 1
            end for
        end if
        if total = 0 then return ""
        return total.ToStr()
    end if
    if m.lazy then return ""
    if name = "Todas" then
        if m.allChannels.count() = 0 then return ""
        return m.allChannels.count().ToStr()
    end if
    if type(m.categoryTotals) <> "roAssociativeArray" or m.categoryTotalsSize <> m.allChannels.count() then
        totals = {}
        for each channel in m.allChannels
            key = safeTrim(channel.category)
            if totals.DoesExist(key) then
                totals[key] = totals[key] + 1
            else
                totals[key] = 1
            end if
        end for
        m.categoryTotals = totals
        m.categoryTotalsSize = m.allChannels.count()
    end if
    value = m.categoryTotals[name]
    if value = invalid then return ""
    return value.ToStr()
end function

function channelInitialsText(name as Dynamic) as String
    words = []
    for each part in safeTrim(name).Split(" ")
        if part <> "" then words.push(part)
    end for
    if words.count() = 0 then return ""
    if words.count() = 1 then return UCase(left(words[0], 3))
    text = ""
    for each word in words
        if len(text) < 3 then text = text + UCase(left(word, 1))
    end for
    return text
end function

' "101 · Categoria" logo depois do titulo.
sub placePreviewMeta(selected as Object)
    parts = [(m.selectedIndex + 1).ToStr()]
    if selected.category <> invalid and safeTrim(selected.category) <> "" then parts.push(safeTrim(selected.category))
    if selected.sources <> invalid then parts.push(selected.sources.count().ToStr() + " fontes")
    text = ""
    for each part in parts
        if text <> "" then text = text + " · "
        text = text + part
    end for
    m.previewMeta.text = text
    m.measure.font = m.previewTitle.font
    m.measure.text = m.previewTitle.text
    titleWidth = Int(m.measure.boundingRect().width)
    if titleWidth > 440 then titleWidth = 440
    m.previewMeta.translation = [1230 + titleWidth + 15, 486]
    m.previewMeta.width = 626 - titleWidth - 15
end sub

sub clearGuideRows()
    m.guideNow.visible = false
    m.guideNowBar.visible = false
    m.guideNowTag.visible = false
    for g = 0 to 3
        m.guideTimes[g].text = ""
        m.guideNames[g].text = ""
        if g > 0 then m.guideLines[g].visible = false
    end for
    m.epgStart.text = ""
    m.epgEnd.text = ""
    m.epgNow.visible = true
end sub

' Guia como no canvas: linha de agora destacada com AGORA, depois as proximas.
sub renderGuideRows(list as Object)
    clearGuideRows()
    if list = invalid or list.count() = 0 then return
    first = list[0]
    if type(first) = "roAssociativeArray" then
        m.epgStart.text = clockText(first.startSec)
        m.epgEnd.text = clockText(first.stopSec)
    end if
    m.epgNow.visible = false
    m.guideNow.visible = true
    m.guideNowBar.visible = true
    m.guideNowTag.visible = true
    for g = 0 to 3
        if g < list.count() and type(list[g]) = "roAssociativeArray" then
            programme = list[g]
            m.guideTimes[g].text = clockText(programme.startSec)
            m.guideNames[g].text = safeTrim(programme.title)
            if g = 0 then
                m.guideTimes[g].color = "0xEEF2F8FF"
                m.guideNames[g].color = "0xEEF2F8FF"
            else
                m.guideTimes[g].color = "0x8C97A8FF"
                m.guideNames[g].color = "0xB8C1CEFF"
                m.guideLines[g].visible = true
            end if
        end if
    end for
end sub

' Volta do player: seleciona o canal que estava tocando e retoma a previa nele.
sub returnToChannel(payload as Object)
    if payload = invalid or payload.id = invalid then return
    if m.visibleChannels = invalid then return
    ' O * do player pode ter mudado os favoritos: coracoes e dica atualizados.
    m.localState = loadLocalState()
    rebuildFavoriteIds()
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
            if payload.previewUrl <> invalid and payload.previewUrl <> "" then
                ' O video da tela cheia ja encolheu para a previa e segue tocando.
                m.prebufferTimer.control = "stop"
                m.prebufferId = ""
                m.previewUrl = payload.previewUrl
                m.previewHint.text = ""
            else
                playSelected()
            end if
            return
        end if
    end for
    if payload.previewUrl <> invalid and payload.previewUrl <> "" then stopPreview()
end sub

' Canal em destaque (para o "rever programas" aberto pelo AppShell).
function selectedChannel() as Object
    if m.visibleChannels = invalid or m.visibleChannels.count() = 0 then return invalid
    return m.visibleChannels[m.selectedIndex]
end function
