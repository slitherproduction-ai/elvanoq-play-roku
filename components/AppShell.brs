sub init()
    i18nAttach(m.top)
    m.localState = loadLocalState()
    m.liveQueue = []
    m.liveQueueKey = -1
    ' Catalogo M3U: versao enviada a cada secao (so reenvia quando muda).
    m.catalogVersion = 0
    m.pushedCatalog = {}
    m.epg = {}
    m.sectionEyebrow = m.top.findNode("sectionEyebrow")
    m.sectionTitle = m.top.findNode("sectionTitle")
    m.sectionDescription = m.top.findNode("sectionDescription")
    m.sectionHint = m.top.findNode("sectionHint")
    m.homeView = m.top.findNode("homeView")
    m.liveTVView = m.top.findNode("liveTVView")
    m.moviesView = m.top.findNode("moviesView")
    m.seriesView = m.top.findNode("seriesView")
    m.searchView = m.top.findNode("searchView")
    m.libraryView = m.top.findNode("libraryView")
    m.settingsView = m.top.findNode("settingsView")
    m.settingsView.observeField("accountRequested", "openDisconnectDialog")
    m.settingsView.observeField("hiddenChanged", "onHiddenCategoriesChanged")
    m.detailView = m.top.findNode("detailView")
    m.playerView = m.top.findNode("playerView")
    ' A previa da TV ao Vivo toca no Video do player.
    m.liveTVView.player = m.playerView
    ' Diagnostico anonimo de reproducao: o player envia junto o codigo da TV.
    m.playerView.deviceCode = m.top.deviceCode
    m.top.observeField("deviceCode", "onDeviceCodeChanged")
    m.moviesView.observeField("selectedItem", "onBrowseItemSelected")
    m.seriesView.observeField("selectedItem", "onBrowseItemSelected")
    m.liveTVView.observeField("playRequested", "onLivePlayRequested")
    m.liveTVView.observeField("epgUpdate", "onLiveEpgUpdate")
    m.homeView.observeField("playRequested", "onHomePlayRequested")
    m.homeView.observeField("selectedItem", "onHomeItemSelected")
    m.searchView.observeField("selectedItem", "onSearchItemSelected")
    m.libraryView.observeField("itemRequested", "onLibraryItemRequested")
    m.detailView.observeField("closeRequested", "onDetailClosed")
    m.detailView.observeField("playRequested", "onPlayRequested")
    m.detailView.observeField("trailerRequested", "onTrailerRequested")
    m.detailView.observeField("episodeRequested", "onEpisodeRequested")
    m.detailView.observeField("seasonRequested", "onSeasonRequested")
    m.detailView.observeField("similarRequested", "onSimilarRequested")
    m.playerView.observeField("closeRequested", "onPlayerClosed")
    m.catchupView = m.top.findNode("catchupView")
    m.catchupView.observeField("programmeSelected", "onCatchupProgrammeSelected")
    m.playerView.observeField("channelRequested", "onPlayerChannelRequested")
    m.playerView.observeField("favoriteRequested", "onPlayerFavoriteRequested")
    m.playerView.observeField("nextEpisodeRequested", "onNextEpisodeRequested")
    m.homeView.observeField("sectionRequested", "onHomeSectionRequested")
    m.moviesView.observeField("categoryRequested", "onBrowseCategoryRequested")
    m.seriesView.observeField("categoryRequested", "onBrowseCategoryRequested")
    m.liveTVView.observeField("categoryRequested", "onLiveCategoryRequested")
    m.liveTVView.observeField("searchRequested", "onLiveSearchRequested")
    m.liveTVView.observeField("prebufferRequest", "onLivePrebufferRequest")
    m.searchView.observeField("searchRequested", "onSearchRequested")
    m.moviesView.observeField("searchRequested", "onBrowseSearchRequested")
    m.seriesView.observeField("searchRequested", "onBrowseSearchRequested")
    m.lazy = false
    m.categoryCache = {}
    m.categoryCacheOrder = []
    m.pendingCategory = {}
    m.searchItems = []
    m.searchToken = left(CreateObject("roDeviceInfo").GetRandomUUID(), 8)
    m.top.observeField("deepLink", "onDeepLink")
    m.top.observeField("storeEdition", "onStoreEditionChanged")
    m.clockTime = m.top.findNode("clockTime")
    m.clockDate = m.top.findNode("clockDate")
    m.clockTime.font = appFont(36, "semibold")
    m.clockTime.color = "0xEEF2F8FF"
    m.clockDate.font = appFont(20, "regular")
    m.clockDate.color = "0xD3D9E2FF"
    clockTimer = m.top.findNode("clockTimer")
    clockTimer.observeField("fire", "updateClock")
    clockTimer.control = "start"
    updateClock()
    m.sectionEyebrow.font = appFont(24, "regular")
    m.sectionEyebrow.color = "0x7FB2FFFF"
    m.sectionTitle.font = appFont(40, "bold")
    m.sectionDescription.font = appFont(24, "regular")
    m.sectionDescription.color = "0xD3D9E2FF"
    m.sectionHint.font = appFont(20, "regular")
    m.sectionHint.color = "0x8C97A8FF"
    m.selectedIndex = 0
    showSection()
    showContentFocus()
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false
    if m.problemDialog <> invalid then return m.problemDialog.callFunc("handleKey", { key: key })
    ' Player em modo previa (quadro da TV ao Vivo): as teclas seguem para a lista.
    if m.playerView.visible and m.playerView.previewActive <> true then return m.playerView.callFunc("handleKey", { key: key, press: press })
    if m.detailView.visible then return m.detailView.callFunc("handleKey", { key: key, press: press })
    if m.catchupView.visible then return isTrue(m.catchupView.callFunc("handleKey", { key: key, press: press }))
    if handleContentKey(key, press) then return true
    if key = "back" then
        ' Dentro de uma secao, Voltar retorna ao Inicio no bloco de origem.
        ' No Inicio, deixa a tecla seguir e a Roku fecha o app.
        if m.selectedIndex = 0 then return false
        goHomeFromSection()
        return true
    end if
    return key = "OK" or key = "left" or key = "right" or key = "up" or key = "down"
end function

sub goHomeFromSection()
    origin = m.selectedIndex
    m.liveTVView.callFunc("stopPreview")
    m.selectedIndex = 0
    showSection()
    m.homeView.callFunc("focusTile", origin)
end sub

sub onHomeSectionRequested()
    section = m.homeView.sectionRequested
    if section < 1 or section > 6 then return
    m.selectedIndex = section
    showSection()
    showContentFocus()
    if section = 4 then openSearchKeyboard()
end sub

sub showContentFocus()
    m.homeView.callFunc("setFocusVisible", true)
    m.moviesView.callFunc("setFocusVisible", true)
    m.seriesView.callFunc("setFocusVisible", true)
    m.searchView.callFunc("setFocusVisible", true)
    m.top.setFocus(true)
end sub

sub updateClock()
    now = CreateObject("roDateTime")
    now.ToLocalTime()
    months = ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"]
    hours = safeTrim(str(now.GetHours()))
    minutes = safeTrim(str(now.GetMinutes()))
    if len(hours) < 2 then hours = "0" + hours
    if len(minutes) < 2 then minutes = "0" + minutes
    m.clockTime.text = hours + ":" + minutes
    m.clockDate.text = safeTrim(str(now.GetDayOfMonth())) + " " + months[now.GetMonth() - 1] + " " + safeTrim(str(now.GetYear()))
end sub

function handleContentKey(key as String, press as Boolean) as Boolean
    if m.selectedIndex = 0 then return isTrue(m.homeView.callFunc("handleKey", { key: key, press: press }))
    if m.selectedIndex = 5 then return isTrue(m.libraryView.callFunc("handleKey", { key: key, press: press }))
    if m.selectedIndex = 4 then
        if isTrue(m.searchView.callFunc("handleKey", { key: key, press: press })) then return true
        if key = "OK" or key = "options" then
            openSearchKeyboard()
            return true
        end if
        return false
    end if
    if m.selectedIndex = 2 then return isTrue(m.moviesView.callFunc("handleKey", { key: key, press: press }))
    if m.selectedIndex = 3 then return isTrue(m.seriesView.callFunc("handleKey", { key: key, press: press }))
    if m.selectedIndex = 6 then
        if key = "replay" and m.top.storeEdition then
            openDisconnectDialog()
            return true
        end if
        digit = pinDigitFromKey(key)
        if digit <> "" then
            m.settingsView.callFunc("enterDigit", digit)
            return true
        end if
        ' Voltar fecha a pagina aberta (Controle parental / Categorias visiveis); no menu, sai de Ajustes.
        return isTrue(m.settingsView.callFunc("handleKey", { key: key, press: press }))
    end if
    if m.selectedIndex = 1 then
        if key = "down" then
            m.liveTVView.callFunc("moveChannel", 1)
            return true
        end if
        if key = "up" then
            if isTrue(m.liveTVView.callFunc("isAtTop")) then return false
            m.liveTVView.callFunc("moveChannel", -1)
            return true
        end if
        if key = "left" then
            m.liveTVView.callFunc("moveFocus", "categories")
            return true
        end if
        if key = "right" then
            m.liveTVView.callFunc("activateRight")
            return true
        end if
        if key = "OK" then
            m.liveTVView.callFunc("confirmSelection")
            return true
        end if
        if key = "options" then
            m.liveTVView.callFunc("toggleFavorite")
            return true
        end if
        ' Rever programas: Replay ou, em controles sem essa tecla, Voltar rapido.
        if key = "replay" or key = "rewind" then
            openCatchupForSelected()
            return true
        end if
        if key = "back" then
            m.liveTVView.callFunc("stopPreview")
            return false
        end if
    end if
    return false
end function

sub returnToHome()
    m.selectedIndex = 0
    showSection()
end sub

sub onHomePlayRequested()
    item = m.homeView.playRequested
    if item = invalid then return
    if item.stream_url = invalid or item.stream_url = "" then
        openCatalogItem(item)
        return
    end if
    playCatalogItem(item, resumePositionFor(item))
end sub

sub onHomeItemSelected()
    item = m.homeView.selectedItem
    if item = invalid then return
    if item.type = "live" then
        playLiveItem(item, [item], 0)
    else
        openCatalogItem(item)
    end if
end sub

'---------- Busca de categorias e canais na TV ao Vivo ----------

sub onLiveSearchRequested()
    request = m.liveTVView.searchRequested
    if request = invalid then return
    m.liveSearchColumn = request.column
    dialog = CreateObject("roSGNode", "StandardKeyboardDialog")
    if request.column = "categories" then
        dialog.title = "Pesquisar categoria"
        dialog.message = ["Parte do nome da categoria"]
    else
        dialog.title = "Pesquisar canais"
        dialog.message = ["Nome do canal ou do programa"]
    end if
    if request.text <> invalid then dialog.text = request.text
    dialog.buttons = ["Pesquisar", "Limpar", "Cancelar"]
    dialog.observeField("buttonSelected", "onLiveSearchKeyboardSelected")
    dialog.observeField("wasClosed", "onLiveSearchKeyboardClosed")
    m.liveSearchKeyboard = dialog
    i18nDialog(dialog)
    m.top.getScene().dialog = dialog
end sub

sub onLiveSearchKeyboardSelected()
    if m.liveSearchKeyboard = invalid then return
    button = m.liveSearchKeyboard.buttonSelected
    text = safeTrim(m.liveSearchKeyboard.text)
    closeLiveSearchKeyboard()
    if button = 0 then
        m.liveTVView.callFunc("setSearchText", { column: m.liveSearchColumn, text: text })
    else if button = 1 then
        m.liveTVView.callFunc("setSearchText", { column: m.liveSearchColumn, text: "" })
    end if
end sub

sub onLiveSearchKeyboardClosed()
    closeLiveSearchKeyboard()
end sub

sub closeLiveSearchKeyboard()
    if m.liveSearchKeyboard = invalid then return
    m.liveSearchKeyboard = invalid
    m.top.getScene().dialog = invalid
    m.top.setFocus(true)
end sub

sub openSearchKeyboard()
    dialog = CreateObject("roSGNode", "StandardKeyboardDialog")
    dialog.title = "Buscar no ELVANOQ Play"
    dialog.message = ["Filmes, séries e canais da sua lista"]
    dialog.buttons = ["Buscar", "Cancelar"]
    dialog.observeField("buttonSelected", "onSearchKeyboardSelected")
    m.searchKeyboard = dialog
    i18nDialog(dialog)
    m.top.getScene().dialog = dialog
end sub

sub onSearchItemSelected()
    item = m.searchView.selectedItem
    if item = invalid then return
    if item.type = "live" then
        playLiveItem(item, [item], 0)
        return
    end if
    openCatalogItem(item)
end sub

sub onLibraryItemRequested()
    requested = m.libraryView.itemRequested
    resolved = resolveCatalogItem(requested)
    if resolved = invalid then return
    if requested.progress_seconds <> invalid and requested.progress_seconds > 0 then
        playCatalogItem(resolved, requested.progress_seconds)
        return
    end if
    openCatalogItem(resolved)
end sub

' Capa mostrada enquanto o filme ou episodio abre (a mesma ja baixada na tela anterior).
function playerCoverFor(item as Object) as String
    if item = invalid or item.type = "live" then return ""
    if item.backdrop <> invalid and safeTrim(item.backdrop) <> "" then return safeTrim(item.backdrop)
    if item.image <> invalid and safeTrim(item.image) <> "" then return safeTrim(item.image)
    if item.logo <> invalid and safeTrim(item.logo) <> "" then return safeTrim(item.logo)
    return ""
end function

sub playCatalogItem(item as Object, resumePosition as Integer)
    if item = invalid or item.stream_url = invalid or item.stream_url = "" then return
    clearEpisodeQueue()
    m.liveQueue = []
    m.liveQueueKey = -1
    m.playerView.liveQueue = []
    m.playerView.liveIndex = 0
    m.playerView.contentTitle = item.title
    m.playerView.contentId = item.id
    m.playerView.contentItem = item
    m.playerView.contentCategory = item.category
    m.playerView.resumePosition = resumePosition
    m.playerView.persistEnabled = true
    m.playerView.nextEpisode = invalid
    m.playerView.skipIntroEnd = 0
    m.playerView.coverUrl = playerCoverFor(item)
    m.playerView.streamUrl = item.stream_url
    m.playerView.visible = true
end sub

sub openCatalogItem(item as Object)
    if item = invalid then return
    m.detailView.similarItems = similarItemsFor(item)
    m.detailView.item = item
    m.detailView.metadata = invalid
    m.detailView.visible = true
    loadMetadata(item, "search", 0, 0)
    if item.series_id <> invalid and safeTrim(item.series_id) <> "" then loadSeriesInfo(item)
end sub

' "Recomendados para voce" (canvas): mesma categoria primeiro, depois o mesmo tipo.
function similarItemsFor(item as Object) as Object
    result = []
    if m.catalog = invalid or item.type = "series" then return result
    seen = {}
    seen[safeTrim(item.id)] = true
    for pass = 0 to 1
        for each candidate in m.catalog
            if result.count() >= 10 then exit for
            if candidate.type = item.type and not seen.DoesExist(safeTrim(candidate.id)) then
                if pass = 1 or safeTrim(candidate.category) = safeTrim(item.category) then
                    if not isParentallyBlockedItem(candidate.category, candidate.id) then
                        result.push(candidate)
                        seen[safeTrim(candidate.id)] = true
                    end if
                end if
            end if
        end for
    end for
    return result
end function

sub onSimilarRequested()
    item = m.detailView.similarRequested
    if item = invalid then return
    openCatalogItem(item)
end sub

sub loadSeriesInfo(item as Object)
    service = CreateObject("roSGNode", "SeriesService")
    apiUrl = item.api_url
    seriesBase = item.series_base
    if m.xtream <> invalid then
        apiUrl = m.xtream.host + "/player_api.php?username=" + m.xtream.userEscaped + "&password=" + m.xtream.passEscaped
        seriesBase = m.xtream.host + "/series/" + m.xtream.userEscaped + "/" + m.xtream.passEscaped + "/"
    end if
    if apiUrl = invalid or seriesBase = invalid then return
    service.apiUrl = apiUrl
    service.seriesBase = seriesBase
    service.seriesId = safeTrim(item.series_id)
    service.observeField("result", "onSeriesInfoResult")
    m.seriesService = service
    service.control = "RUN"
end sub

sub onSeriesInfoResult(event as Object)
    result = event.getRoSGNode().result
    if result = invalid then return
    m.detailView.seriesInfo = result
end sub

function resolveCatalogItem(savedItem as Object) as Object
    if savedItem = invalid or savedItem.id = invalid then return invalid
    if m.catalog <> invalid then
        for each item in m.catalog
            if item.id = savedItem.id then return item
        end for
    end if
    for each item in m.searchItems
        if item.id = savedItem.id then return item
    end for
    ' Lista sob demanda: recria o item com o que ficou salvo no Roku.
    if m.lazy then
        state = loadLocalState()
        for each listName in ["favorites", "continue_watching", "watch_later", "history"]
            for each saved in state[listName]
                if saved.id = savedItem.id then
                    rebuilt = xtreamItemFromSaved(m.xtream, saved)
                    if rebuilt <> invalid then return rebuilt
                end if
            end for
        end for
        rebuilt = xtreamItemFromSaved(m.xtream, savedItem)
        if rebuilt <> invalid then return rebuilt
    end if
    return invalid
end function

' Itens salvos (favoritos, continuar, mais tarde) recriados para o Inicio e a TV ao Vivo.
function savedCatalogItems(kindFilter as String) as Object
    items = []
    if not m.lazy then return items
    known = {}
    if m.catalog <> invalid then
        for each item in m.catalog
            known[item.id] = true
        end for
    end if
    state = loadLocalState()
    for each listName in ["continue_watching", "favorites", "watch_later"]
        for each saved in state[listName]
            if saved.id <> invalid and not known.DoesExist(saved.id) then
                itemType = ""
                if saved.type <> invalid then itemType = saved.type
                if kindFilter = "" or itemType = kindFilter then
                    rebuilt = xtreamItemFromSaved(m.xtream, saved)
                    if rebuilt <> invalid then
                        items.push(rebuilt)
                        known[saved.id] = true
                    end if
                end if
            end if
        end for
    end for
    return items
end function

' Novidades: na lista Xtream, so a semente (categoria de lancamentos), sem misturar
' as categorias abertas durante a navegacao. Nas outras listas, o catalogo todo.
function homeRecentItems() as Dynamic
    ' Regra do Android (filmes mais novos do catalogo inteiro) assim que pronta.
    if m.lazy = true and m.recentTitles <> invalid then return visibleItems(m.recentTitles)
    if m.lazy = true and m.seedItems <> invalid then return visibleItems(m.seedItems)
    return invalid
end function

' ---------- Novidades para voce (regra do Android) ----------
' Mostra na hora a ultima lista guardada desta lista Xtream e atualiza em
' segundo plano (CatalogService mode "recent").
function recentTitlesKey() as String
    if m.xtream = invalid then return ""
    return safeTrim(m.xtream.host) + "|" + safeTrim(m.xtream.username)
end function

sub startRecentTitles()
    m.recentTitles = invalid
    m.recentService = invalid
    if not m.lazy or m.xtream = invalid then return
    saved = ReadAsciiFile("cachefs:/elvanoq-recentes.json")
    if saved <> invalid and saved <> "" then
        data = ParseJson(saved)
        if data <> invalid and type(data) = "roAssociativeArray" and data.key = recentTitlesKey() and type(data.items) = "roArray" and data.items.count() > 0 then m.recentTitles = data.items
    end if
    service = CreateObject("roSGNode", "CatalogService")
    service.mode = "recent"
    service.searchToken = m.searchToken
    service.xtream = m.xtream
    service.categoryNames = m.categoryNames
    service.observeField("result", "onRecentTitlesResult")
    m.recentService = service
    service.control = "RUN"
end sub

sub onRecentTitlesResult(event as Object)
    service = event.getRoSGNode()
    if m.recentService = invalid or not service.isSameNode(m.recentService) then return
    m.recentService = invalid
    result = service.result
    if result = invalid or result.ok <> true or result.items = invalid or result.items.count() = 0 then return
    m.recentTitles = result.items
    WriteAsciiFile("cachefs:/elvanoq-recentes.json", FormatJson({ key: recentTitlesKey(), items: result.items }))
    if m.selectedIndex = 0 then m.homeView.callFunc("setRecentTitles", { items: visibleItems(result.items) })
end sub

function homeItems() as Object
    items = []
    if m.catalog <> invalid then items.Append(m.catalog)
    items.Append(savedCatalogItems(""))
    return items
end function

' ---------- Categorias sob demanda (lista Xtream) ----------

sub onBrowseCategoryRequested(event as Object)
    view = event.getRoSGNode()
    request = view.categoryRequested
    if request = invalid or request.id = invalid then return
    requestCategory(view, request.kind, request.id, request.name)
end sub

sub onLiveCategoryRequested()
    request = m.liveTVView.categoryRequested
    if request = invalid or request.id = invalid then return
    requestCategory(m.liveTVView, "live", request.id, request.name)
end sub

sub requestCategory(view as Object, kind as String, categoryId as String, categoryName as String)
    key = kind + ":" + categoryId
    m.pendingCategory[kind] = key
    if m.categoryCache.DoesExist(key) then
        touchCategoryCache(key)
        view.callFunc("setCategoryItems", { kind: kind, id: categoryId, items: m.categoryCache[key] })
        return
    end if
    if m.xtream = invalid then return
    if m.categoryTasks = invalid then m.categoryTasks = {}
    ' Ja esta baixando (pre-carga ou ida e volta rapida): espera o mesmo pedido.
    if m.categoryTasks.DoesExist(key) then return
    service = CreateObject("roSGNode", "CatalogService")
    service.mode = "category"
    service.kind = kind
    service.categoryId = categoryId
    service.categoryName = categoryName
    service.xtream = m.xtream
    service.observeField("result", "onCategoryResult")
    m.categoryTasks[key] = service
    service.control = "RUN"
end sub

' Lista Xtream: baixa ja a categoria que a TV ao Vivo abre primeiro (a 1a visivel,
' quando nao ha favoritos), para os canais aparecerem na hora ao entrar.
sub prefetchFirstLiveCategory()
    if not m.lazy or m.xtream = invalid then return
    if savedCatalogItems("live").count() > 0 then return
    categories = visibleCategoryList(m.liveCategories, "live")
    if categories = invalid or categories.count() = 0 then return
    first = categories[0]
    key = "live:" + first.id
    if m.categoryCache.DoesExist(key) then return
    if m.categoryTasks = invalid then m.categoryTasks = {}
    if m.categoryTasks.DoesExist(key) then return
    service = CreateObject("roSGNode", "CatalogService")
    service.mode = "category"
    service.kind = "live"
    service.categoryId = first.id
    service.categoryName = first.name
    service.xtream = m.xtream
    service.observeField("result", "onCategoryResult")
    m.categoryTasks[key] = service
    service.control = "RUN"
end sub

sub onCategoryResult(event as Object)
    service = event.getRoSGNode()
    result = service.result
    if result = invalid then return
    key = result.kind + ":" + result.categoryId
    if m.categoryTasks <> invalid then m.categoryTasks.Delete(key)
    items = []
    if result.ok = true and result.items <> invalid then items = result.items
    if result.ok = true then
        m.categoryCache[key] = items
        touchCategoryCache(key)
        trimCategoryCache()
        rebuildCatalogPool()
    end if
    pending = m.pendingCategory[result.kind]
    if pending = invalid or pending <> key then return
    view = invalid
    if result.kind = "movies" then view = m.moviesView
    if result.kind = "series" then view = m.seriesView
    if result.kind = "live" then view = m.liveTVView
    if view = invalid then return
    payload = { kind: result.kind, id: result.categoryId, items: items }
    if result.ok <> true then payload.error = "Não foi possível carregar esta categoria. Tente novamente."
    view.callFunc("setCategoryItems", payload)
end sub

sub touchCategoryCache(key as String)
    order = []
    for each entry in m.categoryCacheOrder
        if entry <> key then order.push(entry)
    end for
    order.push(key)
    m.categoryCacheOrder = order
end sub

' Guarda as ultimas categorias abertas, sem passar de ~12 mil itens na memoria.
sub trimCategoryCache()
    total = 0
    for each key in m.categoryCacheOrder
        total = total + m.categoryCache[key].count()
    end for
    while m.categoryCacheOrder.count() > 1 and (m.categoryCacheOrder.count() > 10 or total > 12000)
        oldest = m.categoryCacheOrder.Shift()
        total = total - m.categoryCache[oldest].count()
        m.categoryCache.Delete(oldest)
    end while
end sub

sub rebuildCatalogPool()
    pool = []
    if m.seedItems <> invalid then pool.Append(m.seedItems)
    for each key in m.categoryCacheOrder
        pool.Append(m.categoryCache[key])
    end for
    m.catalog = pool
end sub

sub onSearchRequested()
    request = m.searchView.searchRequested
    if request = invalid or request.query = invalid then return
    if not m.lazy or m.xtream = invalid then return
    service = CreateObject("roSGNode", "CatalogService")
    service.mode = "search"
    service.query = request.query
    service.searchToken = m.searchToken
    service.categoryNames = m.categoryNames
    service.xtream = m.xtream
    service.observeField("result", "onSearchResult")
    m.searchService = service
    service.control = "RUN"
end sub

sub onSearchResult(event as Object)
    service = event.getRoSGNode()
    if m.searchService = invalid or not service.isSameNode(m.searchService) then return
    result = service.result
    if result = invalid then return
    items = []
    if result.items <> invalid then items = result.items
    items = visibleItems(items)
    m.searchItems = items
    payload = { query: result.query, items: items }
    if result.ok <> true then payload.error = result.message
    m.searchView.callFunc("setResults", payload)
end sub

'---------- Busca dentro de Filmes / Series (titulo ou ator) ----------

sub onBrowseSearchRequested(event as Object)
    view = event.getRoSGNode()
    request = view.searchRequested
    if request = invalid then return
    m.browseSearchView = view
    m.browseSearchKind = request.kind
    dialog = CreateObject("roSGNode", "StandardKeyboardDialog")
    if request.kind = "series" then
        dialog.title = "Buscar séries"
    else
        dialog.title = "Buscar filmes"
    end if
    dialog.message = ["Digite o nome do título ou de um ator"]
    dialog.buttons = ["Buscar", "Cancelar"]
    dialog.observeField("buttonSelected", "onBrowseSearchKeyboardSelected")
    m.browseSearchKeyboard = dialog
    i18nDialog(dialog)
    m.top.getScene().dialog = dialog
end sub

sub onBrowseSearchKeyboardSelected()
    query = ""
    if m.browseSearchKeyboard.buttonSelected = 0 then query = safeTrim(m.browseSearchKeyboard.text)
    m.top.getScene().dialog = invalid
    m.browseSearchKeyboard = invalid
    m.top.setFocus(true)
    if query = "" then return
    m.browseSearchQuery = query
    m.browseSearchView.callFunc("setSearchResults", { query: query, loading: true, items: [] })
    if not m.lazy then
        m.browseSearchView.callFunc("setSearchResults", { query: query, items: visibleItems(localTitleSearch(query, m.browseSearchKind)) })
        return
    end if
    if m.top.storeEdition then
        m.browseSearchPerson = ""
        runBrowseCatalogSearch([])
        return
    end if
    ' Primeiro pergunta ao Portal se o texto e um ator (filmografia via TMDB); depois busca na lista.
    meta = CreateObject("roSGNode", "MetadataService")
    meta.rokuClientId = m.top.rokuClientId
    meta.deviceCode = m.top.deviceCode
    meta.deviceKey = m.top.deviceKey
    meta.title = query
    meta.mode = "person"
    if m.browseSearchKind = "series" then meta.mediaType = "tv" else meta.mediaType = "movie"
    meta.observeField("result", "onBrowsePersonResult")
    m.browsePersonService = meta
    meta.control = "RUN"
end sub

sub onBrowsePersonResult(event as Object)
    service = event.getRoSGNode()
    if m.browsePersonService = invalid or not service.isSameNode(m.browsePersonService) then return
    result = service.result
    titles = []
    person = ""
    if result <> invalid and result.ok = true and type(result.titles) = "roArray" then
        for each entry in result.titles
            if type(entry) = "roAssociativeArray" then
                if entry.title <> invalid and entry.title <> "" then titles.push(entry.title)
                if entry.original_title <> invalid and entry.original_title <> "" and entry.original_title <> entry.title then titles.push(entry.original_title)
            else if entry <> invalid then
                titles.push(entry)
            end if
        end for
        if result.person <> invalid and result.person.name <> invalid then person = result.person.name
    end if
    m.browseSearchPerson = person
    runBrowseCatalogSearch(titles)
end sub

sub runBrowseCatalogSearch(titles as Object)
    service = CreateObject("roSGNode", "CatalogService")
    service.mode = "search"
    service.query = m.browseSearchQuery
    service.kinds = [m.browseSearchKind]
    service.titles = titles
    service.searchToken = m.searchToken
    service.categoryNames = m.categoryNames
    service.xtream = m.xtream
    service.observeField("result", "onBrowseSearchResult")
    m.browseSearchService = service
    service.control = "RUN"
end sub

sub onBrowseSearchResult(event as Object)
    service = event.getRoSGNode()
    if m.browseSearchService = invalid or not service.isSameNode(m.browseSearchService) then return
    result = service.result
    if result = invalid or m.browseSearchView = invalid then return
    items = []
    if result.items <> invalid then items = visibleItems(result.items)
    if m.searchItems.count() > 500 then m.searchItems = []
    for each item in items
        m.searchItems.push(item)
    end for
    payload = { query: result.query, items: items }
    if m.browseSearchPerson <> invalid and m.browseSearchPerson <> "" then payload.person = m.browseSearchPerson
    if result.ok <> true then payload.error = result.message
    m.browseSearchView.callFunc("setSearchResults", payload)
end sub

function localTitleSearch(query as String, kind as String) as Object
    found = []
    needle = lcase(query)
    if m.catalog = invalid then return found
    for each item in m.catalog
        if item.type = kind and item.title <> invalid and instr(1, lcase(item.title), needle) > 0 then
            found.push(item)
            if found.count() >= 300 then exit for
        end if
    end for
    return found
end function

function categoryNameMap(categories as Object) as Object
    names = {}
    names.SetModeCaseSensitive()
    if categories = invalid then return names
    for each category in categories
        names[category.id] = category.name
    end for
    return names
end function

'---------- Categorias visiveis ----------
' Filtro montado uma vez (assocarray) e refeito so quando a lista ou a escolha muda.

sub onHiddenCategoriesChanged()
    m.hiddenFilter = invalid
    bumpCatalogVersion()
end sub

' Catalogo M3U mudou (nova lista ou categorias ocultas): as secoes recebem de novo.
sub bumpCatalogVersion()
    m.catalogVersion = m.catalogVersion + 1
    m.pushedCatalog = {}
end sub

' Lista M3U: a secao ja tem esta versao do catalogo? (copiar milhares de itens
' para a secao a cada entrada travava a navegacao e voltava ao 1o canal).
function catalogAlreadyPushed(section as Integer) as Boolean
    key = section.ToStr()
    pushed = m.pushedCatalog[key]
    if pushed <> invalid and pushed = m.catalogVersion then return true
    m.pushedCatalog[key] = m.catalogVersion
    return false
end function

function hiddenFilter() as Object
    if m.hiddenFilter <> invalid then return m.hiddenFilter
    filter = { any: false, names: {}, anyName: {} }
    filter.names.SetModeCaseSensitive()
    filter.anyName.SetModeCaseSensitive()
    for each kind in ["live", "movies", "series"]
        hidden = hiddenCategorySet(kind)
        names = invalid
        if m.lazy and m.categoryNames <> invalid then names = m.categoryNames[kind]
        for each categoryId in hidden
            name = categoryId
            if m.lazy then
                name = invalid
                if names <> invalid then name = names[categoryId]
            end if
            if name <> invalid then
                filter.names[kind + "|" + name] = true
                filter.anyName[name] = true
                filter.any = true
            end if
        end for
    end for
    m.hiddenFilter = filter
    return filter
end function

function visibleItems(items as Dynamic) as Dynamic
    if items = invalid then return items
    filter = hiddenFilter()
    if not filter.any then return items
    visible = []
    for each item in items
        keep = true
        if item <> invalid and item.category <> invalid and item.type <> invalid then
            kind = item.type
            if kind = "movie" then kind = "movies"
            if filter.names.DoesExist(kind + "|" + item.category) then keep = false
        end if
        if keep then visible.push(item)
    end for
    return visible
end function

function visibleCategoryList(categories as Dynamic, kind as String) as Dynamic
    if categories = invalid then return categories
    hidden = hiddenCategorySet(kind)
    if hidden.count() = 0 then return categories
    visible = []
    for each category in categories
        if not hidden.DoesExist(category.id) then visible.push(category)
    end for
    return visible
end function

function visibleCategoryNames(names as Dynamic) as Dynamic
    if names = invalid then return names
    filter = hiddenFilter()
    if not filter.any then return names
    visible = []
    for each name in names
        if not filter.anyName.DoesExist(name) then visible.push(name)
    end for
    return visible
end function

' Listas para a tela Categorias visiveis: Xtream usa o id da categoria; M3U usa o nome.
function categoryGroupsForSettings() as Object
    if m.lazy then
        return { live: safeList(m.liveCategories), movies: safeList(m.movieCategories), series: safeList(m.seriesCategories) }
    end if
    groups = { live: [], movies: [], series: [] }
    seen = {}
    seen.SetModeCaseSensitive()
    if m.catalog = invalid then return groups
    for each item in m.catalog
        if item <> invalid and item.category <> invalid and item.type <> invalid and item.category <> "" then
            kind = item.type
            if kind = "movie" then kind = "movies"
            key = kind + "|" + item.category
            if groups[kind] <> invalid and not seen.DoesExist(key) then
                seen[key] = true
                groups[kind].push({ id: item.category, name: item.category })
            end if
        end if
    end for
    return groups
end function

function safeList(value as Dynamic) as Object
    if type(value) = "roArray" then return value
    return []
end function

sub pushSectionCatalog()
    if m.catalog = invalid then return
    ' Categorias ocultas (Ajustes > Categorias visiveis) saem das colunas, de "Todos" e das grades.
    if m.selectedIndex = 0 then m.homeView.callFunc("setCatalog", { items: visibleItems(homeItems()), recent: homeRecentItems(), recentOrdered: (m.lazy = true and m.recentTitles <> invalid), categories: visibleCategoryNames(m.categories), xtream: m.xtream })
    if m.lazy then
        if m.selectedIndex = 1 then m.liveTVView.callFunc("setCatalog", { lazy: true, liveCategories: visibleCategoryList(m.liveCategories, "live"), favorites: visibleItems(savedCatalogItems("live")), items: [] })
        if m.selectedIndex = 2 then m.moviesView.callFunc("setCatalog", { lazy: true, categories: visibleCategoryList(m.movieCategories, "movies") })
        if m.selectedIndex = 3 then m.seriesView.callFunc("setCatalog", { lazy: true, categories: visibleCategoryList(m.seriesCategories, "series") })
        if m.selectedIndex = 4 then m.searchView.callFunc("setCatalog", { lazy: true, items: [] })
    else
        if m.selectedIndex < 1 or m.selectedIndex > 4 then return
        if catalogAlreadyPushed(m.selectedIndex) then
            ' Mesma lista: a TV ao Vivo so atualiza favoritos e mantem a posicao.
            if m.selectedIndex = 1 then m.liveTVView.callFunc("setCatalog", { sameCatalog: true })
            return
        end if
        visible = visibleItems(m.catalog)
        if m.selectedIndex = 1 then m.liveTVView.callFunc("setCatalog", { items: visible, categories: visibleCategoryNames(m.categories) })
        if m.selectedIndex = 2 then m.moviesView.callFunc("setCatalog", { items: visible })
        if m.selectedIndex = 3 then m.seriesView.callFunc("setCatalog", { items: visible })
        if m.selectedIndex = 4 then m.searchView.callFunc("setCatalog", { items: visible })
    end if
end sub

sub onLivePlayRequested()
    request = m.liveTVView.playRequested
    if request = invalid or request.item = invalid then return
    item = request.item
    if item = invalid or item.stream_url = invalid or item.stream_url = "" then return
    ' A fila so e lida (e copiada para o player) quando a lista da TV ao Vivo mudou.
    channels = request.channels
    key = request.queueKey
    if key <> invalid then
        if key = m.liveQueueKey and m.liveQueue <> invalid and m.liveQueue.count() > 0 then
            channels = invalid
        else
            channels = m.liveTVView.channelQueue
            if channels = invalid then channels = [item]
        end if
    end if
    playLiveItem(item, channels, request.index)
    if key <> invalid then m.liveQueueKey = key
end sub

' TV ao Vivo pediu para o player bufferizar o canal em foco (ou cancelar).
sub onLivePrebufferRequest()
    if m.playerView.visible then return
    m.playerView.prebufferUrl = m.liveTVView.prebufferRequest
end sub

sub playLiveItem(item as Object, channels as Dynamic, index as Integer)
    if item = invalid or item.stream_url = invalid or item.stream_url = "" then return
    clearEpisodeQueue()
    ' Troca de canal no player (invalid): a fila ja esta la, nao copia de novo.
    if channels <> invalid then
        m.liveQueue = channels
        m.playerView.liveQueue = channels
        m.liveQueueKey = -1
    end if
    m.playerView.liveIndex = index
    m.playerView.liveGuide = liveGuideFor(item)
    m.playerView.contentTitle = item.title
    m.playerView.contentId = item.id
    m.playerView.contentCategory = item.category
    m.playerView.resumePosition = 0
    m.playerView.persistEnabled = false
    m.playerView.nextEpisode = invalid
    m.playerView.skipIntroEnd = 0
    m.playerView.coverUrl = playerCoverFor(item)
    m.playerView.liveFavorite = isLiveFavorite(item)
    m.playerView.streamUrl = item.stream_url
    m.playerView.visible = true
end sub

' Canal (ou alguma fonte da linha agrupada) nos favoritos.
function isLiveFavorite(item as Dynamic) as Boolean
    if item = invalid then return false
    ids = {}
    ids.SetModeCaseSensitive()
    for each saved in loadLocalState().favorites
        if saved.id <> invalid then ids[saved.id] = true
    end for
    if item.id <> invalid and ids.DoesExist(item.id) then return true
    if item.sources <> invalid then
        for each source in item.sources
            if source.id <> invalid and ids.DoesExist(source.id) then return true
        end for
    end if
    return false
end function

sub onPlayerChannelRequested()
    request = m.playerView.channelRequested
    if request = invalid or request.item = invalid then return
    playLiveItem(request.item, invalid, request.index)
end sub

sub onPlayerFavoriteRequested()
    request = m.playerView.favoriteRequested
    if request = invalid or request.id = invalid then return
    ' Linha agrupada (FHD/HD/SD): o * do player vale para todas as fontes, como na lista.
    row = invalid
    if m.liveQueue <> invalid and m.playerView.liveIndex >= 0 and m.playerView.liveIndex < m.liveQueue.count() then row = m.liveQueue[m.playerView.liveIndex]
    if row <> invalid and row.sources <> invalid and row.sources.count() > 1 then
        inRow = false
        for each source in row.sources
            if source.id = request.id then inRow = true
        end for
        if inRow then
            wasFavorite = isLiveFavorite(row)
            state = loadLocalState()
            for each source in row.sources
                if wasFavorite then
                    state.favorites = removeLocalItem(state.favorites, source.id)
                else
                    favorite = {}
                    favorite.Append(source)
                    favorite.kind = "live"
                    state.favorites = upsertLocalItem(state.favorites, favorite)
                end if
            end for
            saveLocalState(state)
            m.localState = state
            m.playerView.liveFavorite = not wasFavorite
            return
        end if
    end if
    item = resolveCatalogItem(request)
    if item = invalid then return
    state = loadLocalState()
    for each favorite in state.favorites
        if favorite.id = item.id then
            removeFavorite(item.id)
            m.playerView.liveFavorite = false
            return
        end if
    end for
    saveFavorite(item)
    m.playerView.liveFavorite = true
end sub

sub onSearchKeyboardSelected()
    if m.searchKeyboard.buttonSelected = 0 then m.searchView.callFunc("setQuery", m.searchKeyboard.text)
    m.top.getScene().dialog = invalid
    m.searchKeyboard = invalid
    m.top.setFocus(true)
end sub

sub onBrowseItemSelected()
    selected = invalid
    if m.selectedIndex = 2 then selected = m.moviesView.selectedItem
    if m.selectedIndex = 3 then selected = m.seriesView.selectedItem
    if selected = invalid then return
    ' Mesmo caminho do Inicio e da Busca: inclui o pedido de temporadas das series.
    openCatalogItem(selected)
end sub

sub loadMetadata(item as Object, mode as String, tmdbId as Integer, seasonNumber as Integer)
    ' Versao da loja nao usa o Portal (sem licenca): os detalhes vem so da propria lista.
    if m.top.storeEdition then return
    if m.top.rokuClientId = "" or m.top.deviceCode = "" or m.top.deviceKey = "" then return
    mediaType = "movie"
    if item <> invalid and item.category <> invalid then
        category = lcase(item.category)
        if instr(1, category, "série") > 0 or instr(1, category, "serie") > 0 or instr(1, category, "series") > 0 then mediaType = "tv"
    end if
    if item <> invalid and item.type <> invalid and item.type = "series" then mediaType = "tv"
    service = CreateObject("roSGNode", "MetadataService")
    service.rokuClientId = m.top.rokuClientId
    service.deviceCode = m.top.deviceCode
    service.deviceKey = m.top.deviceKey
    if item <> invalid and item.title <> invalid then service.title = item.title
    service.mediaType = mediaType
    service.mode = mode
    service.tmdbId = tmdbId
    service.seasonNumber = seasonNumber
    service.observeField("result", "onMetadataResult")
    m.metadataService = service
    service.control = "RUN"
end sub

sub onMetadataResult()
    result = m.metadataService.result
    if result = invalid or result.ok <> true then return
    m.detailView.metadata = result
    if result.mode = "search" and result.item <> invalid and result.item.id <> invalid then
        item = { title: m.detailView.item.title }
        loadMetadata(item, "details", result.item.id, 0)
    else if result.mode = "details" and result.media_type = "tv" and result.item <> invalid and result.item.seasons <> invalid and result.item.seasons.count() > 0 and not detailIsXtreamSeries() then
        m.detailTmdbId = result.item.id
        item = { title: m.detailView.item.title }
        loadMetadata(item, "season", result.item.id, result.item.seasons[0].number)
    end if
end sub

sub onSeasonRequested()
    seasonNumber = m.detailView.seasonRequested
    if seasonNumber < 0 then return
    if m.detailTmdbId = invalid or m.detailTmdbId <= 0 then return
    item = { title: m.detailView.item.title }
    loadMetadata(item, "season", m.detailTmdbId, seasonNumber)
end sub

sub onDetailClosed()
    if m.detailView.closeRequested <> true then return
    m.detailView.visible = false
    m.detailView.closeRequested = false
    showContentFocus()
end sub

sub onPlayRequested()
    item = m.detailView.playRequested
    if item = invalid then return
    if item.stream_url = invalid or item.stream_url = "" then return
    playCatalogItem(item, resumePositionFor(item))
end sub

sub onTrailerRequested()
    trailer = m.detailView.trailerRequested
    if trailer = invalid or trailer.url = invalid or trailer.url = "" then return
    if trailer.id = invalid or trailer.category = invalid then return
    if isParentallyBlockedItem(trailer.category, trailer.id) then return
    clearEpisodeQueue()
    m.liveQueue = []
    m.liveQueueKey = -1
    m.playerView.liveQueue = []
    m.playerView.liveIndex = 0
    m.playerView.contentTitle = trailer.title
    m.playerView.contentId = trailer.id
    m.playerView.contentCategory = trailer.category
    m.playerView.resumePosition = 0
    m.playerView.persistEnabled = false
    m.playerView.nextEpisode = invalid
    m.playerView.skipIntroEnd = 0
    m.playerView.coverUrl = ""
    m.playerView.streamUrl = trailer.url
    m.playerView.visible = true
end sub

sub onEpisodeRequested()
    episode = m.detailView.episodeRequested
    if episode = invalid or episode.url = invalid or episode.url = "" then return
    if episode.parentId = invalid or episode.category = invalid then return
    if isParentallyBlockedItem(episode.category, episode.parentId) then return
    if episode.queue <> invalid and type(episode.queue) = "roArray" then
        m.episodeQueue = episode.queue
    else
        m.episodeQueue = [episode]
    end if
    m.episodeQueueIndex = 0
    m.liveQueue = []
    m.liveQueueKey = -1
    m.playerView.liveQueue = []
    m.playerView.liveIndex = 0
    m.playerView.contentTitle = episode.title
    m.playerView.contentId = episode.id
    m.playerView.contentCategory = episode.category
    m.playerView.resumePosition = resumePositionFor(episode)
    m.playerView.persistEnabled = true
    if episode.introEnd <> invalid then m.playerView.skipIntroEnd = int(episode.introEnd) else m.playerView.skipIntroEnd = 0
    if m.episodeQueue.count() > 1 then
        m.playerView.nextEpisode = m.episodeQueue[1]
    else
        m.playerView.nextEpisode = invalid
    end if
    m.playerView.coverUrl = playerCoverFor(episode)
    m.playerView.streamUrl = episode.url
    m.playerView.visible = true
end sub

sub onNextEpisodeRequested()
    if m.episodeQueue = invalid or m.episodeQueueIndex = invalid then return
    nextIndex = m.episodeQueueIndex + 1
    if nextIndex >= m.episodeQueue.count() then return
    episode = m.episodeQueue[nextIndex]
    if episode = invalid or episode.url = invalid or episode.url = "" then return
    if episode.parentId = invalid or episode.category = invalid then return
    if isParentallyBlockedItem(episode.category, episode.parentId) then return
    m.episodeQueueIndex = nextIndex
    m.liveQueue = []
    m.liveQueueKey = -1
    m.playerView.liveQueue = []
    m.playerView.liveIndex = 0
    m.playerView.contentTitle = episode.title
    m.playerView.contentId = episode.id
    m.playerView.contentCategory = episode.category
    m.playerView.resumePosition = resumePositionFor(episode)
    m.playerView.persistEnabled = true
    if episode.introEnd <> invalid then m.playerView.skipIntroEnd = int(episode.introEnd) else m.playerView.skipIntroEnd = 0
    if m.episodeQueueIndex < m.episodeQueue.count() - 1 then
        m.playerView.nextEpisode = m.episodeQueue[m.episodeQueueIndex + 1]
    else
        m.playerView.nextEpisode = invalid
    end if
    m.playerView.coverUrl = playerCoverFor(episode)
    m.playerView.streamUrl = episode.url
end sub

function resumePositionFor(item as Object) as Integer
    if item = invalid or item.id = invalid then return 0
    state = loadLocalState()
    if state.continue_watching = invalid then return 0
    for each saved in state.continue_watching
        if saved.id = item.id then
            if saved.completed <> invalid and saved.completed = true then return 0
            if saved.progress_seconds <> invalid and saved.progress_seconds > 0 then return int(saved.progress_seconds)
            return 0
        end if
    end for
    return 0
end function

sub onPlayerClosed()
    if m.playerView.closeRequested <> true then return
    ' Android 2.17.29: ao sair do ao vivo, a lista volta com o canal que estava
    ' tocando selecionado (inclusive depois de canal +/-) e a previa continua nele.
    liveItem = invalid
    queue = m.liveQueue
    if queue <> invalid and queue.count() > 0 and m.playerView.liveIndex < queue.count() then liveItem = queue[m.playerView.liveIndex]
    clearEpisodeQueue()
    ' Ao vivo aberto pela TV ao Vivo: o video encolhe para a previa e continua
    ' tocando (sem fechar e reabrir a conexao). Fora dela, para como antes.
    previewUrl = ""
    if liveItem <> invalid and m.selectedIndex = 1 then previewUrl = m.playerView.callFunc("shrinkToPreview")
    if previewUrl = invalid then previewUrl = ""
    if previewUrl = "" then
        m.playerView.callFunc("stopPlayback")
        m.playerView.visible = false
    end if
    ' Zera a URL: sem isso, reabrir o mesmo canal/titulo nao dispara onStreamChanged
    m.playerView.streamUrl = ""
    m.playerView.closeRequested = false
    if m.selectedIndex = 0 then m.homeView.callFunc("setActive", true)
    m.top.setFocus(true)
    if liveItem <> invalid and m.selectedIndex = 1 then m.liveTVView.callFunc("returnToChannel", { id: liveItem.id, previewUrl: previewUrl })
end sub

sub stopPlayback()
    clearEpisodeQueue()
    m.liveTVView.callFunc("stopPreview")
    m.playerView.callFunc("stopPlayback")
    m.playerView.visible = false
    m.playerView.streamUrl = ""
    m.detailView.visible = false
end sub

sub clearEpisodeQueue()
    m.episodeQueue = []
    m.episodeQueueIndex = 0
    m.playerView.nextEpisode = invalid
end sub

sub showSection()
    isHome = m.selectedIndex = 0
    isLive = m.selectedIndex = 1
    isMovies = m.selectedIndex = 2
    isSeries = m.selectedIndex = 3
    isSearch = m.selectedIndex = 4
    isSettings = m.selectedIndex = 6
    m.homeView.visible = isHome
    m.homeView.callFunc("setActive", isHome)
    m.liveTVView.visible = isLive
    m.moviesView.visible = isMovies
    m.seriesView.visible = isSeries
    m.searchView.visible = isSearch
    m.libraryView.visible = m.selectedIndex = 5
    m.settingsView.visible = isSettings
    if not isLive then
        m.liveTVView.callFunc("stopPreview")
        m.liveTVView.callFunc("cancelPrebuffer")
    end if
    m.sectionEyebrow.visible = false
    m.sectionTitle.visible = false
    m.sectionDescription.visible = false
    m.sectionHint.visible = false
    sections = [
        { title: "Início", description: "Seus destaques, conteúdos recentes e continuar assistindo aparecerão aqui quando a lista deste Roku for sincronizada.", hint: "Escolha uma seção nos blocos." },
        { title: "TV ao Vivo", description: "Categorias, canais, preview com áudio e guia de programação serão exibidos nesta área.", hint: "O preview será descarregado ao sair desta tela." },
        { title: "Filmes", description: "Catálogo de filmes, detalhes, favoritos e continuar assistindo.", hint: "A lista sincronizada do Portal abastecerá este catálogo." },
        { title: "Séries", description: "Séries, temporadas expansíveis e episódios em uma experiência otimizada para controle remoto.", hint: "A navegação mantém o foco sempre visível." },
        { title: "Busca", description: "Busca global por canais, filmes, séries e episódios.", hint: "Digite usando o teclado virtual do Roku quando o catálogo estiver disponível." },
        { title: "Minha Lista", description: libraryDescription(), hint: "Favoritos, assistir mais tarde, continuar e histórico ficam neste Roku sem dados sensíveis." },
        { title: "Ajustes", description: "Perfil, controle parental, suporte e informações do dispositivo.", hint: "As opções de licença continuam disponíveis no Portal ELVANOQ." }
    ]
    section = sections[m.selectedIndex]
    m.sectionTitle.text = section.title
    m.sectionDescription.text = section.description
    m.sectionHint.text = section.hint
    pushSectionCatalog()
    if m.selectedIndex = 5 then m.libraryView.callFunc("refresh")
    if isSettings then
        if m.categories <> invalid then m.settingsView.categories = m.categories
        if m.catalog <> invalid then m.settingsView.items = m.catalog
        m.settingsView.categoryGroups = categoryGroupsForSettings()
    end if
end sub

function libraryDescription() as String
    state = loadLocalState()
    return safeTrim(str(state.favorites.count())) + " favoritos, " + safeTrim(str(state.watch_later.count())) + " para assistir mais tarde e " + safeTrim(str(state.continue_watching.count())) + " em andamento."
end function

sub saveFavorite(item as Object)
    state = loadLocalState()
    state.favorites = upsertLocalItem(state.favorites, item)
    saveLocalState(state)
    m.localState = state
end sub

sub removeFavorite(itemId as String)
    state = loadLocalState()
    state.favorites = removeLocalItem(state.favorites, itemId)
    saveLocalState(state)
    m.localState = state
end sub

sub saveProgress(item as Object)
    state = loadLocalState()
    state.continue_watching = upsertLocalItem(state.continue_watching, item)
    saveLocalState(state)
    m.localState = state
end sub

sub applyPlaylist(payload as Object)
    if payload = invalid or type(payload) <> "roAssociativeArray" then return
    savePlaylistMetadata(payload)
    if payload.display_name <> invalid and payload.display_name <> "" then
        m.playlistName = payload.display_name
        if m.selectedIndex = 0 then
            m.sectionDescription.text = "Lista conectada: " + m.playlistName + ". Seus destaques aparecerão aqui conforme o catálogo for carregado."
            m.sectionHint.text = "A sincronização foi concluída com segurança."
        end if
    end if
    if payload.playlist <> invalid and type(payload.playlist) = "roAssociativeArray" then loadCatalog(payload.playlist)
end sub

sub loadCatalog(playlist as Object)
    m.lastPlaylist = playlist
    service = CreateObject("roSGNode", "CatalogService")
    service.playlist = playlist
    service.observeField("result", "onCatalogResult")
    m.catalogService = service
    service.control = "RUN"
end sub

sub onCatalogResult()
    result = m.catalogService.result
    if result = invalid then return
    state = { ok: result.ok = true, message: "", counts: "" }
    if result.message <> invalid then state.message = result.message
    if result.ok = true then state.counts = welcomeCounts(result)
    m.top.catalogState = state
    if result.ok <> true then
        ' A lista nao abriu: janela com o motivo e o que fazer (canvas, tela 4).
        if m.top.storeEdition <> true then showProblem(state.message)
        return
    end if
    m.categories = result.categories
    m.lazy = (result.lazy = true)
    ' Hora do servidor para o guia quando o relogio do aparelho esta errado (ServerClock).
    if result.clockOffset <> invalid then m.global.clockOffset = result.clockOffset
    m.hiddenFilter = invalid
    bumpCatalogVersion()
    m.categoryCache = {}
    m.categoryCacheOrder = []
    m.searchItems = []
    if m.lazy then
        m.xtream = result.xtream
        m.liveCategories = result.liveCategories
        m.movieCategories = result.movieCategories
        m.seriesCategories = result.seriesCategories
        m.categoryNames = { live: categoryNameMap(m.liveCategories), movies: categoryNameMap(m.movieCategories), series: categoryNameMap(m.seriesCategories) }
        m.seedItems = result.channels
        rebuildCatalogPool()
        startRecentTitles()
        prefetchFirstLiveCategory()
    else
        m.xtream = invalid
        m.seedItems = invalid
        m.recentTitles = invalid
        m.recentService = invalid
        m.catalog = result.channels
    end if
    if result.epgUrl <> invalid and result.epgUrl <> "" then loadEpg(result.epgUrl)
    pushSectionCatalog()
    tryDeepLink()
end sub

sub showProblem(message as String)
    closeProblem()
    dialog = CreateObject("roSGNode", "ProblemDialog")
    dialog.message = message
    dialog.observeField("action", "onProblemAction")
    m.top.appendChild(dialog)
    m.problemDialog = dialog
    m.top.setFocus(true)
end sub

sub closeProblem()
    if m.problemDialog = invalid then return
    m.problemDialog.unobserveField("action")
    m.top.removeChild(m.problemDialog)
    m.problemDialog = invalid
end sub

sub onProblemAction()
    if m.problemDialog = invalid then return
    action = m.problemDialog.action
    closeProblem()
    if action = "retry" and m.lastPlaylist <> invalid then loadCatalog(m.lastPlaylist)
end sub

sub loadEpg(epgUrl as String)
    service = CreateObject("roSGNode", "EpgService")
    service.epgUrl = epgUrl
    service.observeField("result", "onEpgResult")
    m.epgService = service
    service.control = "RUN"
end sub

sub onEpgResult()
    result = m.epgService.result
    if result = invalid or result.ok <> true then return
    m.epg = result.entries
    m.liveTVView.callFunc("setEpg", result.entries)
end sub

sub onLiveEpgUpdate()
    update = m.liveTVView.epgUpdate
    if update = invalid then return
    if m.epg = invalid then m.epg = {}
    for each key in update
        m.epg[key] = update[key]
    end for
end sub

function liveGuideFor(item as Object) as Object
    guide = {}
    key = epgKeyFor(item)
    if key = "" then return guide
    if m.epg = invalid or m.epg[key] = invalid then return guide
    ' So programas que ainda nao acabaram (o guia fica na memoria por horas).
    programmes = liveProgrammesNow(m.epg[key])
    if programmes.count() = 0 then return guide
    guide.now = programmes[0]
    if programmes.count() > 1 then guide.next = programmes[1]
    return guide
end function

sub savePlaylistMetadata(payload as Object)
    metadata = { synced_at: CreateObject("roDateTime").ToISOString() }
    if payload.display_name <> invalid then metadata.display_name = payload.display_name
    if payload.server_code <> invalid then metadata.server_code = payload.server_code
    if payload.playlist <> invalid and type(payload.playlist) = "roAssociativeArray" then
        if payload.playlist.source_type <> invalid then metadata.source_type = payload.playlist.source_type
        ' Endereco do servidor (sem usuario/senha): separa as preferencias por lista.
        address = ""
        if type(payload.playlist.credentials) = "roAssociativeArray" and payload.playlist.credentials.host <> invalid then address = payload.playlist.credentials.host
        if address = "" and payload.playlist.url <> invalid then address = payload.playlist.url
        scheme = instr(1, address, "://")
        if scheme > 0 then address = mid(address, scheme + 3)
        slash = instr(1, address, "/")
        if slash > 0 then address = left(address, slash - 1)
        at = instr(1, address, "@")
        if at > 0 then address = mid(address, at + 1)
        if address <> "" then metadata.scope = lcase(address)
    end if
    section = CreateObject("roRegistrySection", "ELVANOQPlay")
    section.Write("playlist_metadata", FormatJson(metadata))
    section.Flush()
end sub

function pinDigitFromKey(key as String) as String
    ' O controle Roku nao tem teclado numerico; o app mobile envia "Lit_5".
    if len(key) = 1 and key >= "0" and key <= "9" then return key
    if len(key) = 5 and left(key, 4) = "Lit_" then
        digit = right(key, 1)
        if digit >= "0" and digit <= "9" then return digit
    end if
    return ""
end function

' callFunc devolve invalid se a funcao falhar; comparar invalid = true derruba o app.
function isTrue(value as Dynamic) as Boolean
    t = type(value)
    if t = "roBoolean" or t = "Boolean" then return value
    return false
end function

function detailIsXtreamSeries() as Boolean
    item = m.detailView.item
    if item = invalid then return false
    return item.series_id <> invalid and safeTrim(item.series_id) <> ""
end function

' ---------- Versao da loja ----------

sub onStoreEditionChanged()
    if not m.top.storeEdition then return
    m.settingsView.storeEdition = true
end sub

sub openDisconnectDialog()
    dialog = CreateObject("roSGNode", "StandardMessageDialog")
    dialog.title = "Conta"
    dialog.message = ["Os dados de acesso da lista serão apagados desta TV. Favoritos e progresso continuam salvos."]
    dialog.buttons = ["Excluir login", "Cancelar"]
    dialog.observeField("buttonSelected", "onDisconnectDialogSelected")
    m.disconnectDialog = dialog
    i18nDialog(dialog)
    m.top.getScene().dialog = dialog
end sub

sub onDisconnectDialogSelected()
    choice = m.disconnectDialog.buttonSelected
    m.top.getScene().dialog = invalid
    m.disconnectDialog = invalid
    m.top.setFocus(true)
    if choice <> 0 then return
    m.selectedIndex = 0
    showSection()
    m.top.disconnectRequested = true
end sub

' ---------- Deep linking (busca e voz da Roku) ----------
' contentId aceito: o id de um item ja conhecido, ou "movie:<stream_id>[:ext]",
' "episode:<id>[:ext]", "series:<series_id>", "channel:<stream_id>".

sub onDeepLink()
    link = m.top.deepLink
    if link = invalid or link.contentId = invalid or link.contentId = "" then return
    m.pendingDeepLink = link
    tryDeepLink()
end sub

sub tryDeepLink()
    link = m.pendingDeepLink
    if link = invalid or m.catalog = invalid then return
    m.pendingDeepLink = invalid
    contentId = safeTrim(link.contentId)
    mediaType = ""
    if link.mediaType <> invalid then mediaType = lcase(safeTrim(link.mediaType))
    item = resolveCatalogItem({ id: contentId })
    if item = invalid then item = deepLinkItem(contentId)
    if item = invalid then return
    m.detailView.visible = false
    if item.type = "live" or mediaType = "live" then
        playLiveItem(item, [item], 0)
    else if item.type = "series" or mediaType = "series" or mediaType = "season" then
        openCatalogItem(item)
    else if item.stream_url <> invalid and item.stream_url <> "" then
        ' Direct to Play: filme/episodio comecam direto, retomando de onde parou.
        playCatalogItem(item, resumePositionFor(item))
    else
        openCatalogItem(item)
    end if
end sub

function deepLinkItem(contentId as String) as Object
    if m.xtream = invalid then return invalid
    parts = contentId.Split(":")
    if parts.count() < 2 then return invalid
    kind = lcase(parts[0])
    sid = safeTrim(parts[1])
    if sid = "" then return invalid
    ext = ""
    if parts.count() > 2 then ext = safeTrim(parts[2])
    if kind = "episode" then
        if ext = "" then ext = "mp4"
        item = { id: contentId, title: "Episódio", category: "", type: "movies", logo: "" }
        item.stream_url = m.xtream.host + "/series/" + m.xtream.userEscaped + "/" + m.xtream.passEscaped + "/" + sid + "." + ext
        return item
    end if
    itemType = ""
    if kind = "movie" then itemType = "movies"
    if kind = "series" then itemType = "series"
    if kind = "channel" then itemType = "live"
    if itemType = "" then return invalid
    if itemType = "movies" and ext = "" then ext = "mp4"
    saved = { id: contentId, type: itemType, sid: sid, ext: ext, title: "" }
    return xtreamItemFromSaved(m.xtream, saved)
end function

' Aviso de pouca memoria da Roku: mantem so a categoria aberta por ultimo e solta o resto.
sub releaseMemory()
    while m.categoryCacheOrder.count() > 1
        oldest = m.categoryCacheOrder.Shift()
        m.categoryCache.Delete(oldest)
    end while
    m.searchItems = []
    if m.lazy then rebuildCatalogPool()
end sub

' ---------- Rever programas (catch-up) ----------

sub openCatchupForSelected()
    channel = m.liveTVView.callFunc("selectedChannel")
    if channel = invalid or type(channel) <> "roAssociativeArray" or not channelHasArchive(channel) then return
    m.liveTVView.callFunc("stopPreview")
    m.catchupView.channel = channel
    m.catchupView.programmes = []
    m.catchupView.message = ""
    m.catchupView.loading = true
    m.catchupView.visible = true
    service = CreateObject("roSGNode", "EpgService")
    service.mode = "archive"
    service.streamUrl = channel.stream_url
    service.streamId = safeTrim(channel.stream_id)
    service.archiveDays = channelArchiveDays(channel)
    service.observeField("result", "onCatchupEpgResult")
    m.catchupService = service
    service.control = "RUN"
end sub

sub onCatchupEpgResult(event as Object)
    service = event.getRoSGNode()
    if m.catchupService = invalid or not service.isSameNode(m.catchupService) then return
    result = service.result
    m.catchupService = invalid
    programmes = []
    if result <> invalid and result.ok = true and type(result.programmes) = "roArray" then programmes = result.programmes
    if result = invalid or result.ok <> true then m.catchupView.message = "Não foi possível carregar a programação deste canal."
    m.catchupView.programmes = programmes
    m.catchupView.loading = false
end sub

sub onCatchupProgrammeSelected()
    programme = m.catchupView.programmeSelected
    channel = m.catchupView.channel
    if programme = invalid or channel = invalid then return
    urls = catchupUrlsFor(channel, programme)
    if urls.count() = 0 then return
    m.catchupView.visible = false
    clearEpisodeQueue()
    m.liveQueue = []
    m.liveQueueKey = -1
    m.playerView.liveQueue = []
    m.playerView.liveIndex = 0
    m.playerView.liveGuide = invalid
    m.playerView.contentTitle = channel.title + "  •  " + programme.title
    m.playerView.contentId = channel.id
    m.playerView.contentItem = invalid
    m.playerView.contentCategory = channel.category
    m.playerView.resumePosition = 0
    m.playerView.persistEnabled = false
    m.playerView.nextEpisode = invalid
    m.playerView.skipIntroEnd = 0
    m.playerView.catchupUrls = urls
    ' Zera antes para o mesmo programa poder ser aberto de novo.
    m.playerView.streamUrl = ""
    m.playerView.streamUrl = urls[0]
    m.playerView.visible = true
end sub


sub onDeviceCodeChanged()
    m.playerView.deviceCode = m.top.deviceCode
end sub

' Tecla repassada pela MainScene quando o foco ficou fora da AppShell.
function remoteKey(params as Object) as Boolean
    if params = invalid or params.key = invalid then return false
    return onKeyEvent(params.key, true)
end function

' Totais mostrados no fim do "Bem-vindo de volta".
function welcomeCounts(result as Object) as String
    if result.lazy = true then
        live = 0
        vod = 0
        if result.liveCategories <> invalid then live = result.liveCategories.count()
        if result.movieCategories <> invalid then vod = vod + result.movieCategories.count()
        if result.seriesCategories <> invalid then vod = vod + result.seriesCategories.count()
        if live + vod = 0 then return ""
        return formatThousands(live) + " " + i18nTr("categorias de canais") + " · " + formatThousands(vod) + " " + i18nTr("de filmes e séries")
    end if
    if result.channels = invalid or result.channels.count() = 0 then return ""
    channels = 0
    for each item in result.channels
        if item.type = "live" then channels = channels + 1
    end for
    return formatThousands(channels) + " " + i18nTr("canais") + " · " + formatThousands(result.channels.count() - channels) + " " + i18nTr("filmes e séries")
end function

function formatThousands(value as Integer) as String
    text = value.ToStr()
    out = ""
    while len(text) > 3
        out = "." + right(text, 3) + out
        text = left(text, len(text) - 3)
    end while
    return text + out
end function
