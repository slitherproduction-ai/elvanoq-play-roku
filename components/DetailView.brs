sub init()
    i18nAttach(m.top)
    m.poster = m.top.findNode("poster")
    m.title = m.top.findNode("title")
    m.meta = m.top.findNode("meta")
    m.genreLabel = m.top.findNode("genreLabel")
    m.overview = m.top.findNode("overview")
    m.watchFocus = m.top.findNode("watchFocus")
    m.listLabel = m.top.findNode("listLabel")
    m.laterLabel = m.top.findNode("laterLabel")
    m.trailerButton = m.top.findNode("trailerButton")
    m.trailerLabel = m.top.findNode("trailerLabel")
    m.actionStatus = m.top.findNode("actionStatus")
    m.seriesLabel = m.top.findNode("seriesLabel")
    m.seasonHint = m.top.findNode("seasonHint")
    m.episodeLabel = m.top.findNode("episodeLabel")
    m.episodeHint = m.top.findNode("episodeHint")
    m.seasonPanel = m.top.findNode("seasonPanel")
    m.selectedAction = 0
    m.selectedSeasonIndex = 0
    m.top.observeField("item", "onItemChanged")
    m.top.observeField("metadata", "onMetadataChanged")
    m.top.observeField("seriesInfo", "onSeriesInfoChanged")
    m.backdrop = m.top.findNode("backdrop")
    m.listPoster = ""
    m.listBackdrop = ""
    m.seasonFocus = m.top.findNode("seasonFocus")
    m.episodesPanel = m.top.findNode("episodesPanel")
    m.episodeFocusBar = m.top.findNode("episodeFocusBar")
    ' Cards de episodio do canvas: 362x203, barra, "N. Nome" e estado (4 inteiros + 1 cortado).
    m.cardCount = 5
    m.cardVisible = 4
    m.cardWidth = 362
    m.cardGap = 24
    m.episodeCards = []
    cardsGroup = m.top.findNode("episodeCards")
    for index = 0 to m.cardCount - 1
        x = index * (m.cardWidth + m.cardGap)
        background = cardsGroup.createChild("RoundRect")
        background.radius = 14
        background.translation = [x, 0]
        background.width = m.cardWidth
        background.height = 203
        background.color = "0x10151FFF"
        thumb = cardsGroup.createChild("Poster")
        thumb.translation = [x, 0]
        thumb.width = m.cardWidth
        thumb.height = 203
        thumb.loadDisplayMode = "scaleToZoom"
        corner = cardsGroup.createChild("RoundRect")
        corner.translation = [x, 0]
        corner.width = m.cardWidth
        corner.height = 203
        corner.radius = 14
        corner.mask = true
        corner.color = "0x080B11FF"
        track = cardsGroup.createChild("RoundRect")
        track.translation = [x, 215]
        track.width = m.cardWidth
        track.height = 4
        track.radius = 3
        track.color = "0xEEF2F81F"
        fill = cardsGroup.createChild("RoundRect")
        fill.translation = [x, 215]
        fill.width = 4
        fill.height = 4
        fill.radius = 3
        fill.color = "0xEEF2F8FF"
        number = cardsGroup.createChild("Label")
        number.translation = [x, 231]
        number.width = m.cardWidth
        number.height = 28
        number.font = appFont(22, "semibold")
        number.color = "0xEEF2F8FF"
        title = cardsGroup.createChild("Label")
        title.translation = [x, 261]
        title.width = m.cardWidth
        title.height = 26
        title.font = appFont(20, "regular")
        title.color = "0x8C97A8FF"
        i18nWalk(title, true)
        m.episodeCards.push({ background: background, thumb: thumb, corner: corner, track: track, fill: fill, number: number, title: title })
    end for
    m.episodeRows = []
    m.episodeOffset = 0
    m.detailFocus = "actions"
    m.top.findNode("eyebrow").font = appFont(20, "medium")
    m.top.findNode("eyebrow").color = "0x8C97A8FF"
    m.title.font = appFont(55, "bold")
    m.title.color = "0xEEF2F8FF"
    m.meta.font = appFont(22, "regular")
    m.meta.color = "0xB8C1CEFF"
    m.genreLabel.font = appFont(20, "regular")
    m.genreLabel.color = "0x7FB2FFFF"
    m.overview.font = appFont(22, "regular")
    m.overview.color = "0xB8C1CEFF"
    m.watchLabel = m.top.findNode("watchLabel")
    m.watchLabel.font = appFont(22, "semibold")
    m.watchLabel.color = "0x080B11FF"
    m.watchExtra = m.top.findNode("watchExtra")
    m.watchExtra.font = appFont(22, "medium")
    m.watchExtra.color = "0x4A5466FF"
    m.watchButton = m.top.findNode("watchButton")
    m.watchIcon = m.top.findNode("watchIcon")
    m.watchBarTrack = m.top.findNode("watchBarTrack")
    m.listButton = m.top.findNode("listButton")
    m.laterButton = m.top.findNode("laterButton")
    m.measure = m.top.findNode("measure")
    for each label in [m.listLabel, m.laterLabel, m.trailerLabel]
        label.font = appFont(22, "medium")
        label.color = "0xEEF2F8FF"
    end for
    m.actionStatus.font = appFont(20, "regular")
    m.actionStatus.color = "0x8C97A8FF"
    backText = m.top.findNode("backText")
    backText.font = appFont(22, "regular")
    backText.color = "0x9AA4B3FF"
    m.clock = m.top.findNode("clock")
    m.clock.font = appFont(22, "semibold")
    m.clock.color = "0xEEF2F8FF"
    m.clockTimer = m.top.findNode("clockTimer")
    m.clockTimer.observeField("fire", "updateDetailClock")
    m.clockTimer.control = "start"
    updateDetailClock()
    m.shadeH = m.top.findNode("shadeH")
    m.shadeV = m.top.findNode("shadeV")
    m.infoGroup = m.top.findNode("infoGroup")
    m.infoValues = []
    for r = 0 to 2
        key = m.top.findNode("infoKey" + r.ToStr())
        key.font = appFont(20, "regular")
        key.color = "0x8C97A8FF"
        value = m.top.findNode("infoValue" + r.ToStr())
        if r = 0 then
            value.font = appFont(26, "semibold")
            value.color = "0xEEF2F8FF"
        else
            value.font = appFont(20, "regular")
            value.color = "0xB8C1CEFF"
        end if
        m.infoValues.push(value)
    end for
    m.recGroup = m.top.findNode("recGroup")
    m.recFocus = m.top.findNode("recFocus")
    m.recPosters = []
    m.recNames = []
    m.recBgs = []
    for i = 0 to 9
        m.recPosters.push(m.top.findNode("recPoster" + i.ToStr()))
        m.recBgs.push(m.top.findNode("recBg" + i.ToStr()))
        name = m.top.findNode("recName" + i.ToStr())
        name.font = appFont(20, "regular")
        name.color = "0xB8C1CEFF"
        m.recNames.push(name)
    end for
    m.recItems = []
    m.recIndex = 0
    m.seasonTabs = m.top.findNode("seasonTabs")
    m.top.findNode("similarTitle").color = "0xEEF2F8FF"
    m.top.findNode("similarHint").color = "0x8C97A8FF"
    m.seriesLabel.font = appFont(26, "semibold")
    m.seriesLabel.color = "0xEEF2F8FF"
    m.seasonHint.font = appFont(20, "regular")
    m.seasonHint.color = "0x8C97A8FF"
    m.episodeLabel.font = appFont(24, "regular")
    m.episodeLabel.color = "0xEEF2F8FF"
    m.episodeHint.font = appFont(20, "regular")
    m.episodeHint.color = "0x8C97A8FF"
    m.episodeFocus = false
    m.selectedEpisodeIndex = 0
    m.top.findNode("similarTitle").font = appFont(22, "semibold")
    m.top.findNode("similarHint").font = appFont(20, "regular")
    m.actionX = [81, 340, 560, 780]
    m.actionW = [240, 200, 200, 160]
    m.actionY = 600
    updateActionFocus()
end sub

sub onMetadataChanged()
    if m.top.metadata = invalid or m.top.metadata.found <> true then return
    ' Series Xtream usam temporadas e episodios do servidor da lista, nao do TMDB.
    if isXtreamSeries() and m.top.metadata.mode = "season" then return
    if m.top.metadata.mode = "season" then
        renderEpisodes(m.top.metadata)
        return
    end if
    if m.top.metadata.item = invalid then return
    details = m.top.metadata.item
    if details.title <> invalid and details.title <> "" then m.title.text = details.title
    if details.overview <> invalid and details.overview <> "" then m.overview.text = details.overview
    if details.release_date <> invalid and len(safeTrim(details.release_date)) >= 4 then m.metaYear = left(safeTrim(details.release_date), 4)
    if numericValue(details.vote_average) > 0 then m.metaRating = numericValue(details.vote_average)
    if details.genres <> invalid and details.genres.count() > 0 then
        m.genreLabel.text = genreSummary(details.genres)
        first = details.genres[0]
        if type(first) = "roAssociativeArray" and first.name <> invalid then m.metaGenre = safeTrim(first.name)
    end if
    if numericValue(details.runtime) > 0 and m.durationSecs = 0 then m.durationSecs = Int(numericValue(details.runtime)) * 60
    if details.seasons <> invalid and details.seasons.count() > 0 then m.metaSeasons = details.seasons.count()
    renderMeta()
    renderInfo()
    if details.poster_path <> invalid and details.poster_path <> "" then
        m.poster.visible = setImageChain(m.poster, [sizedImageFor("https://image.tmdb.org/t/p/w500" + details.poster_path, "detail"), m.listPoster])
    end if
    if details.backdrop_path <> invalid and details.backdrop_path <> "" then
        m.backdrop.visible = setImageChain(m.backdrop, [sizedImageFor("https://image.tmdb.org/t/p/w1280" + details.backdrop_path, "backdrop"), m.listBackdrop])
    end if
    if details.seasons <> invalid and details.seasons.count() > 0 and not isXtreamSeries() then
        m.seasons = details.seasons
        m.selectedSeasonIndex = 0
        m.seriesLabel.visible = true
        m.seasonHint.visible = true
        m.seasonPanel.visible = true
        updateSeasonSelection()
    end if
    m.trailerUrl = trailerUrlFromDetails(details)
    m.trailerButton.visible = m.trailerUrl <> ""
    m.trailerLabel.visible = m.trailerUrl <> ""
    layoutActions()
    if details.recommendations <> invalid and details.recommendations.count() > 0 then m.top.findNode("similarHint").text = recommendationSummary(details.recommendations)
end sub

function trailerUrlFromDetails(details as Object) as String
    candidate = ""
    if details.trailer_url <> invalid then candidate = details.trailer_url
    if candidate = "" and details.trailer <> invalid then
        if type(details.trailer) = "roAssociativeArray" then
            if details.trailer.url <> invalid then candidate = details.trailer.url
        else if type(details.trailer) = "roString" then
            candidate = details.trailer
        end if
    end if
    candidate = safeTrim(candidate)
    if left(candidate, 8) = "https://" then return candidate
    return ""
end function

function genreSummary(genres as Object) as String
    summary = ""
    lastIndex = genres.count() - 1
    if lastIndex > 3 then lastIndex = 3
    for index = 0 to lastIndex
        genre = genres[index]
        if index > 0 then summary = summary + "  •  "
        if type(genre) = "roAssociativeArray" and genre.name <> invalid then
            summary = summary + genre.name
        else
            summary = summary + genre
        end if
    end for
    return summary
end function

function seasonSummary(seasons as Object) as String
    summary = "Temporadas: "
    lastIndex = seasons.count() - 1
    if lastIndex > 5 then lastIndex = 5
    for index = 0 to lastIndex
        season = seasons[index]
        if index > 0 then summary = summary + "  •  "
        summary = summary + season.name + " (" + safeTrim(str(season.episode_count)) + ")"
    end for
    return summary
end function

sub updateSeasonSelection()
    if m.seasons = invalid or m.seasons.count() = 0 then return
    ' Canvas: abas "Temporada N" sublinhadas, sem painel.
    m.seriesLabel.visible = false
    m.seasonHint.visible = false
    m.seasonPanel.visible = false
    m.seasonFocus.visible = false
    m.metaSeasons = m.seasons.count()
    renderMeta()
    renderSeasonTabs()
end sub

sub renderSeasonTabs()
    m.seasonTabs.removeChildrenIndex(m.seasonTabs.getChildCount(), 0)
    if m.seasons = invalid or m.seasons.count() = 0 then
        m.seasonTabs.visible = false
        return
    end if
    m.seasonTabs.visible = true
    divider = m.seasonTabs.createChild("Rectangle")
    divider.translation = [0, 40]
    divider.width = 1758
    divider.height = 1
    divider.color = "0xEEF2F81A"
    ' Janela de abas que acompanha a temporada escolhida.
    first = 0
    if m.selectedSeasonIndex > 5 then first = m.selectedSeasonIndex - 5
    x = 0
    for index = first to m.seasons.count() - 1
        season = m.seasons[index]
        current = index = m.selectedSeasonIndex
        label = m.seasonTabs.createChild("Label")
        label.text = seasonTabText(season, index)
        if current then label.font = appFont(23, "semibold") else label.font = appFont(23, "medium")
        if current then label.color = "0xEEF2F8FF" else label.color = "0x8C97A8FF"
        i18nWalk(label, true)
        m.measure.font = label.font
        m.measure.text = label.text
        width = Int(m.measure.boundingRect().width)
        label.translation = [x, 0]
        label.width = width + 4
        label.height = 30
        if current then
            mark = m.seasonTabs.createChild("Rectangle")
            mark.translation = [x, 38]
            mark.width = width
            mark.height = 3
            if m.detailFocus = "seasons" then mark.color = "0x7FB2FFFF" else mark.color = "0xEEF2F8FF"
        end if
        x = x + width + 35
        if x > 1700 then exit for
    end for
end sub

function seasonTabText(season as Object, index as Integer) as String
    number = index + 1
    value = numericValue(season.number)
    if value > 0 then number = Int(value)
    return "Temporada " + safeTrim(str(number))
end function

' Numero vindo como texto ou numero (TMDB/Xtream variam).
function numericValue(value as Dynamic) as Float
    if value = invalid then return 0
    kind = type(value)
    if kind = "roString" or kind = "String" then return val(value)
    if kind = "roInt" or kind = "Integer" or kind = "roFloat" or kind = "Float" or kind = "roDouble" or kind = "Double" or kind = "LongInteger" or kind = "roLongInteger" then return value
    return 0
end function

function recommendationSummary(items as Object) as String
    summary = "Recomendações: "
    lastIndex = items.count() - 1
    if lastIndex > 3 then lastIndex = 3
    for index = 0 to lastIndex
        if index > 0 then summary = summary + "  •  "
        summary = summary + items[index].title
    end for
    return summary
end function

sub renderEpisodes(payload as Object)
    episodes = payload.episodes
    if episodes = invalid or episodes.count() = 0 then return
    m.episodes = episodes
    m.selectedEpisodeIndex = 0
    m.episodeOffset = 0
    m.episodeHint.visible = true
    renderEpisodeSelection()
end sub

'' Fileira de cards; a janela anda com o episodio selecionado.
sub renderEpisodeSelection()
    if m.episodes = invalid or m.episodes.count() = 0 then return
    m.top.findNode("episodeCards").visible = true
    if m.selectedEpisodeIndex < m.episodeOffset then m.episodeOffset = m.selectedEpisodeIndex
    if m.selectedEpisodeIndex >= m.episodeOffset + m.cardVisible then m.episodeOffset = m.selectedEpisodeIndex - (m.cardVisible - 1)
    state = loadLocalState()
    for slot = 0 to m.cardCount - 1
        index = m.episodeOffset + slot
        card = m.episodeCards[slot]
        visible = index < m.episodes.count()
        card.background.visible = visible
        card.thumb.visible = visible
        card.corner.visible = visible
        card.number.visible = visible
        card.title.visible = visible
        card.track.visible = false
        card.fill.visible = false
        if visible then
            episode = m.episodes[index]
            number = index + 1
            if episode.number <> invalid and type(episode.number) <> "roString" and type(episode.number) <> "String" and episode.number > 0 then number = episode.number
            card.number.text = safeTrim(str(number)) + ". " + episodeDisplayName(episode)
            progress = episodeProgress(state, number)
            duration = 0
            if episode.duration_secs <> invalid then duration = Int(val(safeTrim(str(episode.duration_secs))))
            if duration <= 0 and progress.duration > 0 then duration = progress.duration
            durationText = ""
            if duration > 0 then durationText = Int((duration + 59) / 60).ToStr() + " min"
            if progress.done then
                card.title.text = "✓ Assistido"
                if durationText <> "" then card.title.text = "✓ " + durationText + " · Assistido"
                card.title.color = "0x5EE0A8FF"
            else if progress.pct > 0 then
                card.title.text = "Restam " + Int((progress.left + 59) / 60).ToStr() + " min"
                if durationText <> "" then card.title.text = durationText + " · " + card.title.text
                card.title.color = "0x8C97A8FF"
            else
                card.title.text = durationText
                card.title.color = "0x8C97A8FF"
            end if
            if progress.done or progress.pct > 0 then
                card.track.visible = true
                card.fill.visible = true
                pct = progress.pct
                if progress.done then pct = 1
                card.fill.width = 4 + Int((m.cardWidth - 4) * pct)
            end if
            image = ""
            if episode.image <> invalid then image = episode.image
            if image = "" and m.top.item <> invalid and m.top.item.backdrop <> invalid then image = m.top.item.backdrop
            if image = "" and m.top.item <> invalid and m.top.item.logo <> invalid then image = m.top.item.logo
            card.thumb.uri = sizedImageFor(image, "still")
        end if
    end for
    focused = m.detailFocus = "episodes" or m.episodeFocus = true
    m.episodeFocusBar.visible = focused
    slot = m.selectedEpisodeIndex - m.episodeOffset
    m.episodeFocusBar.translation = [81 + slot * (m.cardWidth + m.cardGap) - 7, 564 - 7]
    m.episodeFocusBar.width = m.cardWidth + 14
    m.episodeFocusBar.height = 203 + 14
end sub

' Progresso salvo do episodio (id "<serie>:episode:<numero>").
function episodeProgress(state as Object, number as Dynamic) as Object
    result = { done: false, pct: 0, left: 0, duration: 0 }
    if m.top.item = invalid then return result
    id = m.top.item.id + ":episode:" + safeTrim(str(number))
    for each listName in ["continue_watching", "history"]
        for each saved in state[listName]
            if saved.id = id then
                if saved.completed = true then
                    result.done = true
                    return result
                end if
                if saved.duration_seconds <> invalid and saved.duration_seconds > 0 and saved.progress_seconds <> invalid then
                    result.duration = saved.duration_seconds
                    result.pct = saved.progress_seconds / saved.duration_seconds
                    if result.pct > 1 then result.pct = 1
                    result.left = saved.duration_seconds - saved.progress_seconds
                    if result.left < 0 then result.left = 0
                    return result
                end if
            end if
        end for
    end for
    return result
end function

function episodeStreamUrl(episode as Object) as String
    if episode = invalid then return ""
    candidate = ""
    if episode.stream_url <> invalid then candidate = episode.stream_url
    if candidate = "" and episode.playback_url <> invalid then candidate = episode.playback_url
    if candidate = "" and episode.url <> invalid then candidate = episode.url
    candidate = safeTrim(candidate)
    ' IPTV providers may expose authorized episode streams over HTTP.
    ' The URL stays only in memory and is never logged or persisted locally.
    if left(candidate, 8) = "https://" or left(candidate, 7) = "http://" then return candidate
    return ""
end function

function episodeDisplayName(episode as Object) as String
    if episode <> invalid and episode.name <> invalid and episode.name <> "" then return episode.name
    return "Episódio"
end function

function episodeSkipIntroEnd(episode as Object) as Integer
    if episode = invalid then return 0
    value = 0
    if episode.intro_end_seconds <> invalid then value = int(episode.intro_end_seconds)
    if value <= 0 and episode.introEnd <> invalid then value = int(episode.introEnd)
    if value < 0 then value = 0
    return value
end function

function episodeRequestAt(index as Integer) as Object
    if m.episodes = invalid or index < 0 or index >= m.episodes.count() then return invalid
    episode = m.episodes[index]
    streamUrl = episodeStreamUrl(episode)
    if streamUrl = "" then return invalid
    episodeNumber = index + 1
    if episode.number <> invalid then episodeNumber = int(episode.number)
    request = { url: streamUrl, title: m.top.item.title + " • " + episodeDisplayName(episode), id: m.top.item.id + ":episode:" + safeTrim(str(episodeNumber)), parentId: m.top.item.id, category: m.top.item.category, introEnd: episodeSkipIntroEnd(episode) }
    return request
end function

function authorizedEpisodeQueue(startIndex as Integer) as Object
    queue = []
    if m.episodes = invalid then return queue
    for index = startIndex to m.episodes.count() - 1
        request = episodeRequestAt(index)
        if request = invalid then exit for
        queue.push(request)
    end for
    return queue
end function

sub onItemChanged()
    if m.top.item = invalid then return
    item = m.top.item
    m.title.text = item.title
    m.metaYear = ""
    if item.year <> invalid then m.metaYear = safeTrim(item.year)
    m.metaGenre = ""
    m.metaRating = 0
    if item.rating <> invalid then m.metaRating = val(safeTrim(item.rating))
    m.metaSeasons = 0
    m.durationSecs = 0
    m.director = ""
    m.cast = ""
    m.genreLabel.text = ""
    m.overview.text = ""
    if item.plot <> invalid then m.overview.text = safeTrim(item.plot)
    m.listPoster = ""
    if item.logo <> invalid then m.listPoster = sizedImageFor(item.logo, "detail")
    m.poster.visible = setImageChain(m.poster, [m.listPoster])
    ' Fundo: imagem larga da lista (series). Sem ela, a capa so vira fundo se
    ' for do TMDB, pedida em 1280 px; capa pequena ampliada ficava borrada.
    m.listBackdrop = ""
    if item.backdrop <> invalid and item.backdrop <> "" and item.backdrop <> item.logo then
        m.listBackdrop = sizedImageFor(item.backdrop, "backdrop")
    else if isTmdbImage(item.logo) then
        m.listBackdrop = sizedImageFor(item.logo, "backdrop")
    end if
    m.backdrop.visible = setImageChain(m.backdrop, [m.listBackdrop])
    m.top.findNode("similarHint").visible = false
    m.top.findNode("similarHint").text = ""
    m.actionStatus.text = ""
    m.trailerUrl = ""
    m.seasons = invalid
    m.selectedSeasonIndex = 0
    m.xtreamEpisodes = invalid
    m.episodes = invalid
    m.episodeFocus = false
    m.episodeLabel.visible = false
    m.episodeHint.visible = false
    m.trailerButton.visible = false
    m.trailerLabel.visible = false
    m.seasonPanel.visible = false
    m.seasonFocus.visible = false
    m.episodesPanel.visible = false
    m.episodeFocusBar.visible = false
    m.top.findNode("episodeCards").visible = false
    m.episodeOffset = 0
    m.detailFocus = "actions"
    m.selectedAction = 0
    m.watchFocus.visible = true
    m.seasonTabs.visible = false
    if isXtreamSeries() then m.actionStatus.text = "Carregando temporadas…"
    layoutKind()
    renderMeta()
    renderInfo()
    renderRecs()
    if not isSeriesItem() then requestVodInfo(item)
    updateCollectionLabels()
end sub

sub updateCollectionLabels()
    if m.top.item = invalid then return
    state = loadLocalState()
    if collectionContains(state.favorites, m.top.item.id) then
        m.listLabel.text = "Na Minha Lista"
    else
        m.listLabel.text = "Minha Lista"
    end if
    if collectionContains(state.watch_later, m.top.item.id) then
        m.laterLabel.text = "Salvo para depois"
    else
        m.laterLabel.text = "Mais tarde"
    end if
    updateWatchLabel(state)
    layoutActions()
end sub

function collectionContains(items as Object, itemId as String) as Boolean
    if items = invalid then return false
    for each current in items
        if current.id = itemId then return true
    end for
    return false
end function

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false
    if isXtreamSeries() and m.seasons <> invalid and m.seasons.count() > 0 then
        handled = handleSeriesKey(key)
        if handled then return true
    end if
    if key = "back" then
        if m.episodeFocus then
            m.episodeFocus = false
            renderEpisodeSelection()
            return true
        end if
        m.top.closeRequested = true
        return true
    end if
    if key = "options" and m.episodes <> invalid and m.episodes.count() > 0 then
        m.episodeFocus = not m.episodeFocus
        renderEpisodeSelection()
        return true
    end if
    if m.episodeFocus then
        if key = "left" and m.selectedEpisodeIndex > 0 then
            m.selectedEpisodeIndex = m.selectedEpisodeIndex - 1
            renderEpisodeSelection()
            return true
        end if
        if key = "right" and m.selectedEpisodeIndex < m.episodes.count() - 1 then
            m.selectedEpisodeIndex = m.selectedEpisodeIndex + 1
            renderEpisodeSelection()
            return true
        end if
        if key = "OK" then
            queue = authorizedEpisodeQueue(m.selectedEpisodeIndex)
            if queue.count() = 0 then
                m.actionStatus.text = "Este episódio ainda não possui reprodução autorizada na sua lista."
                return true
            end if
            request = queue[0]
            request.queue = queue
            m.top.episodeRequested = request
            return true
        end if
        return key = "left" or key = "right" or key = "up" or key = "down"
    end if
    if m.detailFocus = "recs" then
        if key = "up" then
            setRecFocus(false)
        else if key = "left" and m.recIndex > 0 then
            m.recIndex = m.recIndex - 1
            setRecFocus(true)
        else if key = "right" and m.recIndex < m.recItems.count() - 1 then
            m.recIndex = m.recIndex + 1
            setRecFocus(true)
        else if key = "OK" then
            m.top.similarRequested = m.recItems[m.recIndex]
        end if
        return true
    end if
    if key = "down" and m.seasons = invalid and m.recItems.count() > 0 then
        setRecFocus(true)
        return true
    end if
    maxAction = 2
    if m.trailerUrl <> invalid and m.trailerUrl <> "" then maxAction = 3
    if key = "right" and m.selectedAction < maxAction then
        m.selectedAction = m.selectedAction + 1
        updateActionFocus()
        return true
    end if
    if key = "left" and m.selectedAction > 0 then
        m.selectedAction = m.selectedAction - 1
        updateActionFocus()
        return true
    end if
    if key = "down" and m.seasons <> invalid and m.selectedSeasonIndex < m.seasons.count() - 1 then
        m.selectedSeasonIndex = m.selectedSeasonIndex + 1
        updateSeasonSelection()
        if m.xtreamEpisodes <> invalid then
            renderXtreamSeason()
        else
            m.top.seasonRequested = m.seasons[m.selectedSeasonIndex].number
        end if
        return true
    end if
    if key = "up" and m.seasons <> invalid and m.selectedSeasonIndex > 0 then
        m.selectedSeasonIndex = m.selectedSeasonIndex - 1
        updateSeasonSelection()
        if m.xtreamEpisodes <> invalid then
            renderXtreamSeason()
        else
            m.top.seasonRequested = m.seasons[m.selectedSeasonIndex].number
        end if
        return true
    end if
    if key = "OK" then
        runAction()
        return true
    end if
    return false
end function

function handleKey(event as Object) as Boolean
    return onKeyEvent(event.key, event.press)
end function

sub updateActionFocus()
    ' Principal: contorno azul por fora; demais: fundo leve com contorno claro.
    focused = m.detailFocus = "actions"
    m.watchFocus.visible = focused and m.selectedAction = 0
    m.watchFocus.translation = [m.actionX[0] - 7, m.actionY - 7]
    m.watchFocus.width = m.actionW[0] + 14
    buttons = [invalid, m.listButton, m.laterButton, m.trailerButton]
    for index = 1 to 3
        if focused and m.selectedAction = index then
            buttons[index].color = "0xEEF2F81A"
            buttons[index].borderColor = "0xEEF2F88C"
        else
            buttons[index].color = "0x00000000"
            buttons[index].borderColor = "0xEEF2F838"
        end if
    end for
end sub

' ---------- Canvas: tipo, meta, coluna de informacoes, botoes e recomendados ----------

function isSeriesItem() as Boolean
    item = m.top.item
    if item = invalid then return false
    return isXtreamSeries() or item.type = "series"
end function

sub layoutKind()
    series = isSeriesItem()
    if series then
        m.backdrop.height = 777
        m.shadeH.uri = "pkg:/images/canvas/series_h.png"
        m.shadeH.height = 787
        m.shadeV.uri = "pkg:/images/canvas/series_v.png"
        m.shadeV.height = 787
        m.title.translation = [81, 190]
        m.title.font = appFont(52, "bold")
        m.meta.translation = [81, 254]
        m.meta.font = appFont(20, "regular")
        m.overview.translation = [81, 288]
        m.overview.font = appFont(23, "regular")
        m.overview.width = 812
        m.actionY = 380
        m.infoGroup.visible = false
        m.recGroup.visible = false
        m.top.findNode("similarTitle").visible = false
        m.clock.visible = false
    else
        m.backdrop.height = 1080
        m.shadeH.uri = "pkg:/images/canvas/detail_h.png"
        m.shadeH.height = 1080
        m.shadeV.uri = "pkg:/images/canvas/detail_v.png"
        m.shadeV.height = 1080
        m.title.translation = [81, 300]
        m.title.font = appFont(55, "bold")
        m.meta.translation = [81, 380]
        m.meta.font = appFont(22, "regular")
        m.overview.translation = [81, 422]
        m.overview.font = appFont(22, "regular")
        m.overview.width = 860
        m.actionY = 600
        m.infoGroup.visible = true
        m.clock.visible = true
    end if
    m.seasonTabs.visible = false
end sub

' "2010 · Fantasia · 15 min · ★ 7,4" (series: "· 3 temporadas").
sub renderMeta()
    if m.top.item = invalid then return
    parts = []
    if m.metaYear <> invalid and m.metaYear <> "" then parts.push(m.metaYear)
    genre = m.metaGenre
    if genre = invalid or genre = "" then genre = safeTrim(m.top.item.category)
    if genre <> "" then parts.push(genre)
    if isSeriesItem() then
        if m.metaSeasons = 1 then parts.push("1 temporada")
        if m.metaSeasons > 1 then parts.push(safeTrim(str(m.metaSeasons)) + " temporadas")
    else if m.durationSecs > 0 then
        parts.push(safeTrim(str(Int((m.durationSecs + 59) / 60))) + " min")
    end if
    if m.metaRating > 0 then
        rating = Int(m.metaRating * 10 + 0.5)
        parts.push("★ " + safeTrim(str(Int(rating / 10))) + "," + safeTrim(str(rating mod 10)))
    end if
    text = ""
    for each part in parts
        if text <> "" then text = text + " · "
        text = text + part
    end for
    m.meta.text = text
end sub

sub renderInfo()
    if m.top.item = invalid or isSeriesItem() then return
    values = ["", m.director, m.cast]
    if m.durationSecs > 0 then
        remaining = m.durationSecs - resumeSeconds()
        if remaining < 0 then remaining = 0
        values[0] = clockAt(CreateObject("roDateTime").AsSeconds() + remaining)
    end if
    for r = 0 to 2
        value = values[r]
        if value = invalid then value = ""
        m.infoValues[r].text = value
        m.top.findNode("infoKey" + r.ToStr()).visible = value <> ""
        m.top.findNode("infoLine" + r.ToStr()).visible = value <> ""
    end for
end sub

function clockAt(seconds as Integer) as String
    moment = CreateObject("roDateTime")
    moment.FromSeconds(seconds)
    moment.ToLocalTime()
    hours = moment.GetHours()
    minutes = moment.GetMinutes()
    text = safeTrim(str(hours)) + ":"
    if hours < 10 then text = "0" + text
    if minutes < 10 then text = text + "0"
    return text + safeTrim(str(minutes))
end function

sub updateDetailClock()
    m.clock.text = clockAt(CreateObject("roDateTime").AsSeconds())
end sub

function savedProgress(state as Object) as Object
    if m.top.item = invalid then return invalid
    for each saved in state.continue_watching
        if saved.id = m.top.item.id then return saved
    end for
    return invalid
end function

function resumeSeconds() as Integer
    saved = savedProgress(loadLocalState())
    if saved = invalid or saved.progress_seconds = invalid then return 0
    return saved.progress_seconds
end function

' Filme com progresso: "Continuar · restam N min" com barra no botao.
sub updateWatchLabel(state as Object)
    m.watchExtra.text = ""
    m.watchBarTrack.visible = false
    if m.top.item = invalid then return
    if isSeriesItem() then
        m.watchLabel.text = "Assistir"
        saved = invalid
        for each entry in state.continue_watching
            if entry.id <> invalid and left(entry.id, len(m.top.item.id) + 9) = m.top.item.id + ":episode:" then
                saved = entry
                exit for
            end if
        end for
        if saved <> invalid then
            number = mid(saved.id, len(m.top.item.id) + 10)
            m.watchLabel.text = "Continuar E" + number
        end if
        return
    end if
    saved = savedProgress(state)
    if saved = invalid or saved.progress_seconds = invalid or saved.progress_seconds <= 0 then
        m.watchLabel.text = "Assistir"
        return
    end if
    m.watchLabel.text = "Continuar"
    if saved.duration_seconds <> invalid and saved.duration_seconds > saved.progress_seconds then
        m.watchExtra.text = "· restam " + safeTrim(str(Int((saved.duration_seconds - saved.progress_seconds + 59) / 60))) + " min"
        m.watchBarTrack.visible = true
        m.watchBarTrack.width = Int(m.actionW[0] * saved.progress_seconds / saved.duration_seconds)
    end if
end sub

' Botoes no tamanho do texto: 29 + icone 22 + 12 + texto + 29; gap 14.
sub layoutActions()
    m.measure.font = m.watchLabel.font
    m.measure.text = m.watchLabel.text
    labelWidth = Int(m.measure.boundingRect().width)
    extraWidth = 0
    if m.watchExtra.text <> "" then
        m.measure.font = m.watchExtra.font
        m.measure.text = m.watchExtra.text
        extraWidth = 10 + Int(m.measure.boundingRect().width)
    end if
    y = m.actionY
    widths = [29 + 22 + 12 + labelWidth + extraWidth + 29, 0, 0, 0]
    labels = [m.watchLabel, m.listLabel, m.laterLabel, m.trailerLabel]
    for index = 1 to 3
        m.measure.font = labels[index].font
        m.measure.text = labels[index].text
        widths[index] = 29 + Int(m.measure.boundingRect().width) + 29
    end for
    x = 81
    m.actionX = [81, 0, 0, 0]
    m.actionW = widths
    m.watchButton.translation = [81, y]
    m.watchButton.width = widths[0]
    m.watchButton.height = 70
    m.watchIcon.translation = [110, y + 24]
    m.watchLabel.translation = [144, y]
    m.watchExtra.translation = [144 + labelWidth + 10, y]
    m.watchBarTrack.translation = [81, y + 66]
    buttons = [m.watchButton, m.listButton, m.laterButton, m.trailerButton]
    x = 81 + widths[0] + 14
    for index = 1 to 3
        ' Series: so Assistir e Minha Lista (canvas).
        show = true
        if index = 2 and isSeriesItem() then show = false
        if index = 3 then show = m.trailerUrl <> invalid and m.trailerUrl <> ""
        buttons[index].visible = show
        labels[index].visible = show
        if show then
            m.actionX[index] = x
            buttons[index].translation = [x, y]
            buttons[index].width = widths[index]
            buttons[index].height = 70
            labels[index].translation = [x, y]
            labels[index].width = widths[index]
            labels[index].height = 70
            x = x + widths[index] + 14
        end if
    end for
    m.actionStatus.translation = [81, y + 84]
    updateActionFocus()
end sub

sub renderRecs()
    items = m.top.similarItems
    m.recItems = []
    if items <> invalid and not isSeriesItem() then
        for each item in items
            if m.recItems.count() < 10 and item.id <> m.top.item.id then m.recItems.push(item)
        end for
    end if
    m.recIndex = 0
    show = m.recItems.count() > 0 and not isSeriesItem()
    m.recGroup.visible = show
    m.top.findNode("similarTitle").visible = show
    for i = 0 to 9
        has = i < m.recItems.count()
        m.recPosters[i].visible = has
        m.recBgs[i].visible = has
        m.recNames[i].visible = has
        if has then
            item = m.recItems[i]
            m.recNames[i].text = item.title
            uri = ""
            if item.logo <> invalid then uri = sizedImageFor(item.logo, "poster")
            m.recPosters[i].uri = uri
        end if
    end for
    m.recFocus.visible = false
end sub

sub setRecFocus(enabled as Boolean)
    if enabled then
        m.detailFocus = "recs"
        m.recFocus.translation = [81 + m.recIndex * 168 - 7, 783]
        m.recFocus.visible = true
    else
        m.detailFocus = "actions"
        m.recFocus.visible = false
    end if
    updateActionFocus()
end sub

' Filme: duracao, direcao e elenco do get_vod_info (so na memoria).
sub requestVodInfo(item as Object)
    if item.stream_url = invalid or instr(1, item.stream_url, "/movie/") = 0 then return
    task = CreateObject("roSGNode", "VodInfoService")
    task.streamUrl = item.stream_url
    task.itemId = item.id
    task.observeField("result", "onVodInfo")
    m.vodInfoTask = task
    task.control = "RUN"
end sub

sub onVodInfo(event as Object)
    result = event.getRoSGNode().result
    if result = invalid or m.top.item = invalid or result.itemId <> m.top.item.id then return
    if result.director <> invalid then m.director = result.director
    if result.cast <> invalid then m.cast = result.cast
    if result.durationSecs <> invalid and result.durationSecs > 0 then m.durationSecs = result.durationSecs
    if result.genre <> invalid and result.genre <> "" and (m.metaGenre = invalid or m.metaGenre = "") then m.metaGenre = firstGenre(result.genre)
    if result.year <> invalid and result.year <> "" and (m.metaYear = invalid or m.metaYear = "") then m.metaYear = result.year
    if result.plot <> invalid and result.plot <> "" and m.overview.text = "" then m.overview.text = result.plot
    if result.backdrop <> invalid and result.backdrop <> "" and m.listBackdrop = "" then
        m.listBackdrop = sizedImageFor(result.backdrop, "backdrop")
        m.backdrop.visible = setImageChain(m.backdrop, [m.listBackdrop])
    end if
    renderMeta()
    renderInfo()
end sub

function firstGenre(value as String) as String
    text = safeTrim(value)
    for each separator in [",", "/"]
        at = instr(1, text, separator)
        if at > 0 then text = safeTrim(left(text, at - 1))
    end for
    return text
end function

sub runAction()
    if m.top.item = invalid then return
    item = m.top.item
    if m.selectedAction = 0 then
        if isParentallyBlockedItem(item.category, item.id) then
            m.actionStatus.text = "Conteúdo protegido. Valide o PIN em Ajustes para assistir."
        else if isXtreamSeries() then
            ' Serie: "Assistir" toca o episodio selecionado da temporada atual.
            if m.episodes = invalid or m.episodes.count() = 0 then
                m.actionStatus.text = "Carregando episódios…"
            else
                queue = authorizedEpisodeQueue(m.selectedEpisodeIndex)
                if queue.count() > 0 then
                    request = queue[0]
                    request.queue = queue
                    m.top.episodeRequested = request
                end if
            end if
        else
            m.top.playRequested = item
        end if
    else if m.selectedAction = 1 then
        state = loadLocalState()
        if collectionContains(state.favorites, item.id) then
            state.favorites = removeLocalItem(state.favorites, item.id)
            m.actionStatus.text = "Removido dos favoritos."
        else
            state.favorites = upsertLocalItem(state.favorites, item)
            m.actionStatus.text = "Adicionado aos favoritos."
        end if
        saveLocalState(state)
        updateCollectionLabels()
    else if m.selectedAction = 2 then
        state = loadLocalState()
        if collectionContains(state.watch_later, item.id) then
            state.watch_later = removeLocalItem(state.watch_later, item.id)
            m.actionStatus.text = "Removido de assistir mais tarde."
        else
            state.watch_later = upsertLocalItem(state.watch_later, item)
            m.actionStatus.text = "Adicionado para assistir mais tarde."
        end if
        saveLocalState(state)
        updateCollectionLabels()
    else if m.trailerUrl <> invalid and m.trailerUrl <> "" then
        m.top.trailerRequested = { url: m.trailerUrl, title: item.title + " • Trailer", id: item.id, category: item.category }
    end if
end sub

function isXtreamSeries() as Boolean
    item = m.top.item
    if item = invalid then return false
    return item.series_id <> invalid and safeTrim(item.series_id) <> ""
end function

sub onSeriesInfoChanged()
    info = m.top.seriesInfo
    if info = invalid or m.top.item = invalid then return
    if safeTrim(info.seriesId) <> safeTrim(m.top.item.series_id) then return
    if info.ok <> true then
        m.actionStatus.text = info.message
        return
    end if
    m.seasons = info.seasons
    m.xtreamEpisodes = info.episodes
    m.selectedSeasonIndex = 0
    m.seriesLabel.visible = true
    m.seasonHint.visible = true
    m.seasonPanel.visible = true
    updateSeasonSelection()
    renderXtreamSeason()
    updateCollectionLabels()
    m.actionStatus.text = ""
end sub

sub renderXtreamSeason()
    if m.seasons = invalid or m.xtreamEpisodes = invalid then return
    season = m.seasons[m.selectedSeasonIndex]
    key = ""
    if season.key <> invalid then key = season.key
    if key = "" then key = str(season.number).Trim()
    list = m.xtreamEpisodes[key]
    if list = invalid then
        return
    end if
    m.episodeFocus = false
    renderEpisodes({ episodes: list })
end sub

' Navegacao das series: acoes -> temporadas -> episodios.
function handleSeriesKey(key as String) as Boolean
    if m.detailFocus = "actions" then
        if key = "down" then
            setDetailFocus("seasons")
            return true
        end if
        return key = "up"
    end if
    if key = "back" then
        setDetailFocus("actions")
        return true
    end if
    if m.detailFocus = "seasons" then
        if key = "left" and m.selectedSeasonIndex > 0 then
            m.selectedSeasonIndex = m.selectedSeasonIndex - 1
            renderXtreamSeason()
            updateSeasonSelection()
        else if key = "right" and m.selectedSeasonIndex < m.seasons.count() - 1 then
            m.selectedSeasonIndex = m.selectedSeasonIndex + 1
            renderXtreamSeason()
            updateSeasonSelection()
        else if key = "up" then
            setDetailFocus("actions")
        else if (key = "down" or key = "OK") and m.episodes <> invalid and m.episodes.count() > 0 then
            setDetailFocus("episodes")
        end if
        return true
    end if
    ' episodios (fileira horizontal)
    if key = "up" then
        setDetailFocus("seasons")
    else if key = "left" and m.selectedEpisodeIndex > 0 then
        m.selectedEpisodeIndex = m.selectedEpisodeIndex - 1
        renderEpisodeSelection()
    else if key = "right" and m.selectedEpisodeIndex < m.episodes.count() - 1 then
        m.selectedEpisodeIndex = m.selectedEpisodeIndex + 1
        renderEpisodeSelection()
    else if key = "OK" then
        queue = authorizedEpisodeQueue(m.selectedEpisodeIndex)
        if queue.count() = 0 then
            m.actionStatus.text = "Este episódio não possui reprodução disponível na sua lista."
        else
            request = queue[0]
            request.queue = queue
            m.top.episodeRequested = request
        end if
    end if
    return true
end function

sub setDetailFocus(zone as String)
    m.detailFocus = zone
    m.episodeFocus = false
    updateActionFocus()
    m.seasonFocus.visible = false
    renderSeasonTabs()
    if m.episodes <> invalid then renderEpisodeSelection()
end sub

' Nenhuma imagem respondeu: o fundo fica so com a cor e os degrades, e o
' cartao da capa fica vazio em vez de mostrar uma imagem quebrada.
sub onImageChainStatus(event as Object)
    if not advanceImageChain(event) then event.getRoSGNode().visible = false
end sub
