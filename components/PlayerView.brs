sub init()
    i18nAttach(m.top)
    m.video = m.top.findNode("video")
    logCodecSupport()
    m.title = m.top.findNode("title")
    m.hint = m.top.findNode("hint")
    m.trackStatus = m.top.findNode("trackStatus")
    m.liveGuideLabel = m.top.findNode("liveGuideLabel")
    m.timelineProgress = m.top.findNode("timelineProgress")
    m.timeLabel = m.top.findNode("timeLabel")
    m.controlFocus = m.top.findNode("controlFocus")
    m.controls = m.top.findNode("controls")
    m.osdBackground = m.top.findNode("osdBackground")
    m.osdTimer = m.top.findNode("osdTimer")
    m.nextEpisodeTimer = m.top.findNode("nextEpisodeTimer")
    m.retryTimer = m.top.findNode("retryTimer")
    m.liveRetries = 0
    m.stallTimer = m.top.findNode("stallTimer")
    m.openTimer = m.top.findNode("openTimer")
    m.openAttempts = 0
    m.stallClock = CreateObject("roTimespan")
    m.stallAttempts = 0
    m.lastProgressPos = -1
    m.lastGoodPos = 0
    m.stallArmed = false
    m.resumeNotice = false
    m.lastProgressAt = 0
    m.pendingStallSeek = 0
    m.catchupIndex = -1
    m.catchupList = []
    m.errorPanel = m.top.findNode("errorPanel")
    m.errorRetryAllowed = false
    errorStyles = [["errorTitle", 34, "bold", "0xEEF2F8FF"], ["errorMessage", 22, "regular", "0xB8C1CEFF"], ["errorButtonLabel", 24, "semibold", "0x080B11FF"], ["errorFooter", 18, "regular", "0x8C97A8FF"]]
    for each style in errorStyles
        label = m.top.findNode(style[0])
        label.font = appFont(style[1], style[2])
        label.color = style[3]
    end for
    m.nextEpisodePanel = m.top.findNode("nextEpisodePanel")
    m.nextEpisodeTitle = m.top.findNode("nextEpisodeTitle")
    m.nextEpisodeHint = m.top.findNode("nextEpisodeHint")
    m.topShade = m.top.findNode("topShade")
    m.bottomShade = m.top.findNode("bottomShade")
    m.backLabel = m.top.findNode("backLabel")
    m.contentBadge = m.top.findNode("contentBadge")
    m.nowPlayingLabel = m.top.findNode("nowPlayingLabel")
    m.trackPanel = m.top.findNode("trackPanel")
    m.trackPanelTitle = m.top.findNode("trackPanelTitle")
    m.trackPanelValue = m.top.findNode("trackPanelValue")
    m.controlLabels = [m.top.findNode("controlBack"), m.top.findNode("controlPlay"), m.top.findNode("controlForward"), m.top.findNode("controlAudio"), m.top.findNode("controlSubtitles"), m.top.findNode("controlSource")]
    m.title.font = appFont(46, "bold")
    m.title.color = "0xEEF2F8FF"
    m.hint.font = appFont(22, "regular")
    m.hint.color = "0xAEB7C4FF"
    ' Canvas: trackStatus vira o tempo da direita ("Termina às ..." / fim do programa).
    m.trackStatus.font = appFont(20, "regular")
    m.trackStatus.color = "0x8C97A8FF"
    m.liveGuideLabel.font = appFont(25, "semibold")
    m.liveGuideLabel.color = "0xEEF2F8FF"
    m.liveNextLabel = m.top.findNode("liveNextLabel")
    m.liveNextLabel.font = appFont(20, "regular")
    m.liveNextLabel.color = "0x8C97A8FF"
    m.timeLabel.font = appFont(20, "semibold")
    m.timeLabel.color = "0xEEF2F8FF"
    m.timeCenter = m.top.findNode("timeCenter")
    m.fontTimeFilm = appFont(20, "semibold")
    m.fontTimeLive = appFont(20, "regular")
    m.timeCenter.font = appFont(20, "regular")
    m.timeCenter.color = "0x8C97A8FF"
    m.liveDot = m.top.findNode("liveDot")
    m.liveWord = m.top.findNode("liveWord")
    m.liveWord.font = appFont(22, "semibold")
    m.liveWord.color = "0xEEF2F8FF"
    m.measure = m.top.findNode("measure")
    m.roundFocus = m.top.findNode("roundFocus")
    m.controlIcons = []
    for index = 0 to 5
        m.controlIcons.push(m.top.findNode("controlIcon" + index.ToStr()))
    end for
    m.zapArrows = m.top.findNode("zapArrows")
    m.zapArrows.font = appFont(14, "regular")
    m.zapArrows.color = "0xEEF2F8FF"
    ' A dica de teclas antiga nao existe no canvas (o rotulo segue como estado do OSD).
    m.controls.font = appFont(20, "regular")
    m.controls.color = "0x00000000"
    m.controls.text = "←/→ selecionar   •   OK confirmar"
    m.backLabel.font = appFont(40, "bold")
    m.contentBadge.font = appFont(18, "bold")
    m.contentBadge.color = "0x7FB2FFFF"
    m.nowPlayingLabel.font = appFont(22, "regular")
    m.nowPlayingLabel.color = "0xB8C1CEFF"
    m.trackPanelTitle.font = appFont(20, "regular")
    m.trackPanelTitle.color = "0x7FB2FFFF"
    m.trackPanelValue.font = appFont(20, "regular")
    m.trackPanelValue.color = "0xD7E3F0FF"
    m.nextEpisodeTitle.font = appFont(26, "semibold")
    m.nextEpisodeTitle.color = "0x7FB2FFFF"
    m.nextEpisodeHint.font = appFont(20, "regular")
    m.nextEpisodeHint.color = "0xD7E3F0FF"
    for each label in m.controlLabels
        label.font = appFont(22, "medium")
        label.color = "0xEEF2F8FF"
    end for
    m.sourcePanel = m.top.findNode("sourcePanel")
    m.zapHint = m.top.findNode("zapHint")
    m.zapKeys = m.top.findNode("zapKeys")
    m.zapHint.font = appFont(22, "regular")
    m.zapHint.color = "0xB8C1CEFF"
    m.favKeyHint = m.top.findNode("favKeyHint")
    m.favKeyHeart = m.top.findNode("favKeyHeart")
    m.favKeyLabel = m.top.findNode("favKeyLabel")
    m.favKeyLabel.font = appFont(22, "semibold")
    m.favKeyLabel.color = "0xEEF2F8FF"
    favKeyText = m.top.findNode("favKeyText")
    favKeyText.font = appFont(36, "bold")
    favKeyText.color = "0xBFD7FFFF"
    m.top.observeField("liveFavorite", "renderFavoriteKey")
    m.sourcePanelBg = m.top.findNode("sourcePanelBg")
    m.sourcePanelTitle = m.top.findNode("sourcePanelTitle")
    m.sourcePanelTitle.font = appFont(20, "medium")
    m.sourceRowFocus = m.top.findNode("sourceRowFocus")
    m.sourceRows = []
    m.sourceTagBgs = []
    m.sourceTags = []
    for i = 0 to 6
        row = m.top.findNode("sourceRow" + i.toStr())
        row.font = appFont(26, "semibold")
        m.sourceRows.push(row)
        m.sourceTagBgs.push(m.top.findNode("sourceTagBg" + i.toStr()))
        tag = m.top.findNode("sourceTag" + i.toStr())
        tag.font = appFont(16, "bold")
        m.sourceTags.push(tag)
    end for
    m.sourcePanelOpen = false
    m.sourceFocus = 0
    m.pillBackgrounds = []
    for index = 0 to 5
        m.pillBackgrounds.push(m.top.findNode("pillBg" + index.ToStr()))
    end for
    ' Topo a direita: relogio e, em filmes e episodios, "termina as".
    m.contentBadge.font = appFont(22, "semibold")
    m.contentBadge.color = "0xEEF2F8FF"
    m.contentBadge.width = 500
    m.contentBadge.translation = [1339, 43]
    m.openingCover = m.top.findNode("openingCover")
    m.openingArt = m.top.findNode("openingArt")
    m.openingAnimation = m.top.findNode("openingAnimation")
    m.openingTitle = m.top.findNode("openingTitle")
    m.openingTitle.font = appFont(44, "bold")
    m.openingTitle.color = "0xEEF2F8FF"
    openingEyebrow = m.top.findNode("openingEyebrow")
    openingEyebrow.font = appFont(20, "medium")
    openingEyebrow.color = "0x8C97A8FF"
    m.liveQueue = []
    m.video.notificationInterval = 1
    m.video.observeField("state", "onVideoState")
    m.video.observeField("position", "onPositionChanged")
    m.osdTimer.observeField("fire", "onOsdTimerFired")
    m.nextEpisodeTimer.observeField("fire", "onNextEpisodeTimerFired")
    m.retryTimer.observeField("fire", "onRetryTimer")
    m.stallTimer.observeField("fire", "onStallTick")
    m.openTimer.observeField("fire", "onOpenTimeout")
    ' Barra de tempo com foco (Android 2.17.48)
    m.timelineTrack = m.top.findNode("timelineTrack")
    m.timelineKnob = m.top.findNode("timelineKnob")
    m.seekTimer = m.top.findNode("seekTimer")
    m.seekTimer.observeField("fire", "onSeekTimerFired")
    telInit()
    m.seekClock = CreateObject("roTimespan")
    m.seekFocus = false
    m.seekTarget = -1
    m.seekPresses = 0
    m.seekDirection = 0
    ' Copia local da fila de canais: ler m.top.liveQueue copia a lista inteira
    ' a cada acesso (campo de interface), e isLivePlayback()/hasSources() sao
    ' chamados varias vezes por abertura e a cada atualizacao de posicao.
    m.top.observeField("liveQueue", "onLiveQueueChanged")
    m.prebuffering = false
    m.prebufferFailed = false
    m.prebufferSource = ""
    m.prebufferClock = CreateObject("roTimespan")
    m.top.observeField("prebufferUrl", "onPrebufferUrl")
    ' Previa da TV ao Vivo neste mesmo Video (no quadro 626x352 da previa).
    m.backdrop = m.top.findNode("backdrop")
    m.previewBadge = m.top.findNode("previewBadge")
    badgeText = m.top.findNode("previewBadgeText")
    badgeText.font = appFont(19, "bold")
    badgeText.color = "0xEEF2F8FF"
    m.previewing = false
    m.previewSource = ""
    m.previewContent = invalid
    m.top.observeField("previewUrl", "onPreviewUrl")
    ' Troca de canal por ▲/▼: os toques seguidos se acumulam e so o canal final
    ' abre (antes cada toque abria uma conexao, e listas de 1 tela recusavam).
    m.zapIndex = -1
    m.zapTimer = CreateObject("roSGNode", "Timer")
    m.zapTimer.duration = 0.4
    m.zapTimer.repeat = false
    m.zapTimer.observeField("fire", "onZapTimer")
    m.top.observeField("streamUrl", "onStreamChanged")
    m.top.observeField("contentTitle", "onTitleChanged")
    m.selectedControl = 1
    m.lastPersistedSecond = -30
    updateControlFocus()
end sub

sub onTitleChanged()
    m.title.text = m.top.contentTitle
end sub

sub onStreamChanged()
    if m.top.streamUrl = "" then return
    m.zapIndex = -1
    m.zapTimer.control = "stop"
    ' Prebuffer de mais de 25 s: ao vivo ficaria atrasado em relacao a transmissao
    ' (ou o servidor ja derrubou a conexao parada e viria erro + reconexao). Abre do zero.
    reusePrebuffer = m.prebuffering and not m.prebufferFailed and m.prebufferSource = m.top.streamUrl and m.prebufferClock.TotalSeconds() <= 25
    ' OK na TV ao Vivo com a previa deste canal tocando: o video so cresce.
    promotePreview = m.previewing and m.previewSource = m.top.streamUrl and m.previewContent <> invalid and m.video.state <> "error" and m.video.state <> "stopped" and m.video.state <> "finished"
    if m.previewing then exitPreviewLayout()
    m.prebuffering = false
    closeSourcePanel()
    cancelNextEpisode(false)
    m.skipIntroAvailable = m.top.skipIntroEnd > 0
    m.subtitlesDisabled = false
    m.lastPersistedSecond = -30
    m.shouldRestorePosition = m.top.resumePosition > 0
    m.liveRetries = 0
    m.formatFallbackTried = false
    m.hasPlayed = false
    telStartSession()
    ' Troca automatica de fonte em andamento mantem as fontes ja tentadas.
    if m.sourcePending = true then
        m.sourcePending = false
    else
        m.sourceTried = {}
    end if
    renderSourceControl()
    ' Uma troca de qualidade em andamento mantem a lista de versoes ja tentadas.
    if m.qualityFallbackPending = true then
        m.qualityFallbackPending = false
    else
        m.qualityTried = {}
    end if
    m.retryTimer.control = "stop"
    m.seekTimer.control = "stop"
    m.seekTarget = -1
    m.seekFocus = false
    resetStallWatch()
    hidePlayerError()
    ' Menos trabalho por segundo (Android 2.17.25): 1 s so com "Pular abertura",
    ' senao a cada 4 s. ATENCAO: o campo position do Video so muda nesse
    ' intervalo, e a retomada automatica (20 s ao vivo / 30 s VOD) depende dele.
    ' Com 30 s no ao vivo a posicao ficava parada e o canal era reaberto a toa
    ' (tela preta e volta). O intervalo tem de ficar bem abaixo dos limites.
    if m.top.skipIntroEnd > 0 then
        m.positionInterval = 1
    else
        m.positionInterval = 4
    end if
    ' Com os controles na tela, a barra anda a cada segundo.
    if m.controls.visible then m.video.notificationInterval = 1 else m.video.notificationInterval = m.positionInterval
    if isParentallyBlockedItem(m.top.contentCategory, m.top.contentId) then
        m.video.control = "stop"
        m.hint.text = "Conteúdo protegido. Valide o PIN em Ajustes para assistir."
        showOsd()
        return
    end if
    if promotePreview and isLivePlayback() then
        content = m.previewContent
        content.title = m.top.contentTitle
        m.previewContent = invalid
        m.previewSource = ""
        m.catchupIndex = -1
        m.catchupList = []
        m.resumeNotice = false
        m.currentContent = content
        hideOpeningCover()
        m.hint.text = "Voltar · Lista de canais"
        if m.video.state = "playing" then
            ' Ja tocando: o estado nao muda, entao marca aqui o que o "playing" marcaria.
            m.hasPlayed = true
            telOnPlaying()
            rememberWorkingLiveFormat(content.url)
            m.controlLabels[1].text = "Pausar"
        else
            if m.video.state = "paused" then m.video.control = "resume"
            armOpenTimeout()
        end if
        m.stallTimer.control = "start"
        renderLiveGuide()
        showOsd()
        return
    end if
    m.previewContent = invalid
    m.previewSource = ""
    ' TV sem H.265: pula direto para HD/SD quando o canal e sabidamente HEVC,
    ' em vez de esperar o erro -5 (economiza alguns segundos por canal).
    if isLivePlayback() and m.hevcSupported <> true and shouldSkipHevcVariant(m.top.contentTitle) then
        if tryLowerQualityChannel() then
            m.video.control = "stop"
            m.hint.text = "Abrindo versão compatível com esta TV…"
            showOsd()
            return
        end if
    end if
    url = m.top.streamUrl
    ' Rever programa: lista de formatos alternativos, tentados em ordem.
    m.catchupIndex = -1
    m.catchupList = []
    if m.top.catchupUrls <> invalid and m.top.catchupUrls.count() > 0 then
        ' Consome a lista: a proxima reproducao comum nao herda o "rever".
        m.catchupList = m.top.catchupUrls
        m.top.catchupUrls = []
        m.catchupIndex = 0
        url = m.catchupList[0]
    else if isLivePlayback() then
        ' Ao vivo: escolha manual (HLS/TS) ou o formato que ja abriu nesta lista.
        url = preferredLiveUrl(url)
    end if
    if reusePrebuffer and isLivePlayback() and m.catchupIndex < 0 and m.prebufferContent <> invalid then
        ' Canal ja bufferizado enquanto o foco estava nele: so da play.
        content = m.prebufferContent
        content.title = m.top.contentTitle
        m.prebufferContent = invalid
        m.resumeNotice = false
        m.currentContent = content
        showOpeningCover()
        m.video.control = "play"
        m.stallTimer.control = "start"
        armOpenTimeout()
        m.hint.text = "Voltar · Lista de canais"
        renderLiveGuide()
        return
    end if
    m.prebufferContent = invalid
    content = CreateObject("roSGNode", "ContentNode")
    ' DNS seguro: servidor que precisou do IP abre pelo IP (com o Host original).
    ElvDns_ApplyToContent(content, url)
    content.title = m.top.contentTitle
    streamFormat = streamFormatForUrl(url)
    if streamFormat <> "" then content.streamFormat = streamFormat
    ' Ao vivo: comeca no ponto mais recente do HLS em vez de bufferizar a janela inteira.
    if isLivePlayback() then content.live = true
    ' Retomar filme/episodio: comeca direto no ponto (PlayStart) em vez de abrir
    ' do inicio e depois pular, o que bufferizava duas vezes.
    m.resumeNotice = false
    if m.shouldRestorePosition and not isLivePlayback() then
        content.PlayStart = m.top.resumePosition
        m.shouldRestorePosition = false
        m.resumeNotice = true
    end if
    m.currentContent = content
    showOpeningCover()
    m.video.content = content
    m.video.control = "play"
    m.stallTimer.control = "start"
    armOpenTimeout()
    if isLivePlayback() then
        m.hint.text = "Voltar · Lista de canais"
        renderLiveGuide()
    else
        m.hint.text = "Voltar"
        m.liveGuideLabel.visible = false
        m.liveNextLabel.visible = false
    end if
end sub

' Programa no ar agora e o seguinte. O guia chega na abertura do canal: quando
' o programa atual acaba, o "a seguir" vira o atual (antes a barra ficava cheia
' e o titulo velho ate trocar de canal).
function liveGuideNow() as Object
    out = {}
    guide = m.top.liveGuide
    if guide = invalid then return out
    current = guide.now
    upcoming = guide.next
    if type(current) <> "roAssociativeArray" then return out
    nowSec = serverNowSeconds()
    if current.stopSec <> invalid and current.stopSec > 0 and current.stopSec <= nowSec then
        if type(upcoming) = "roAssociativeArray" and (upcoming.stopSec = invalid or upcoming.stopSec = 0 or upcoming.stopSec > nowSec) then
            out["now"] = upcoming
        end if
        return out
    end if
    out["now"] = current
    if type(upcoming) = "roAssociativeArray" then out["next"] = upcoming
    return out
end function

sub renderLiveGuide()
    guideNow = liveGuideNow()
    if not isLivePlayback() or guideNow.now = invalid or m.zapIndex >= 0 then
        m.liveGuideLabel.visible = false
        m.liveNextLabel.visible = false
        return
    end if
    nowTitle = ""
    if guideNow.now.title <> invalid then nowTitle = guideNow.now.title
    nextText = programmeText(guideNow.next)
    if nowTitle = "" and nextText = "" then
        m.liveGuideLabel.visible = false
        m.liveNextLabel.visible = false
        return
    end if
    ' Canvas: programa atual a esquerda e "A seguir · 19:30 Titulo" a direita.
    m.liveGuideLabel.text = nowTitle
    m.liveGuideLabel.visible = m.osdBackground.visible
    m.liveNextLabel.text = ""
    if nextText <> "" then m.liveNextLabel.text = "A seguir · " + nextText
    m.liveNextLabel.visible = m.osdBackground.visible and nextText <> ""
end sub

function programmeText(programme as Dynamic) as String
    if programme = invalid or type(programme) <> "roAssociativeArray" then return ""
    title = ""
    if programme.title <> invalid then title = programme.title
    if title = "" then return ""
    if programme.start <> invalid and len(programme.start) >= 12 then
        return mid(programme.start, 9, 2) + ":" + mid(programme.start, 11, 2) + " " + title
    end if
    return title
end function

' Capa da abertura: so filmes e episodios, so ate o primeiro quadro.
sub showOpeningCover()
    cover = m.top.coverUrl
    if isLivePlayback() or cover = invalid or cover = "" then
        hideOpeningCover()
        return
    end if
    m.openingArt.uri = sizedImageFor(cover, "backdrop")
    m.openingTitle.text = m.top.contentTitle
    m.openingCover.visible = true
    m.openingAnimation.control = "start"
end sub

sub hideOpeningCover()
    if m.openingCover.visible = false then return
    m.openingAnimation.control = "stop"
    m.openingCover.visible = false
end sub

' "21:40   •   termina às 22:12" (o fim so para filmes e episodios).
sub updateClockBadge()
    now = CreateObject("roDateTime")
    now.ToLocalTime()
    ' Canvas: so o relogio no canto; o "Termina as" fica embaixo, a direita.
    m.contentBadge.text = clockText(now)
end sub

function clockAt(seconds as Dynamic) as String
    if seconds = invalid or seconds <= 0 then return ""
    moment = CreateObject("roDateTime")
    moment.FromSeconds(seconds)
    moment.ToLocalTime()
    return clockText(moment)
end function

function clockText(moment as Object) as String
    return twoDigits(moment.GetHours()) + ":" + twoDigits(moment.GetMinutes())
end function

sub onVideoState()
    state = m.video.state
    ' Prebuffer: o player nao esta na tela; erro so descarta o buffer.
    if m.prebuffering then
        if state = "error" then m.prebufferFailed = true
        return
    end if
    ' Previa: so informa a TV ao Vivo (sem reconexoes nem telas de erro).
    if m.previewing then
        if state = "error" then
            m.top.previewState = "error:" + safeTrim(str(m.video.errorCode))
        else
            m.top.previewState = state
        end if
        return
    end if
    if state = "playing" or state = "error" or state = "finished" or state = "stopped" then hideOpeningCover()
    if m.video.state = "error" then print "ELVANOQ video error code="; m.video.errorCode; " retry="; m.liveRetries
    telOnVideoState(state)
    ' Rever programa: erro passa para o proximo formato; sem nenhum, avisa (nao cai para o ao vivo).
    if m.catchupIndex >= 0 and m.video.state = "error" then
        if tryNextCatchupUrl() then return
        m.stallTimer.control = "stop"
        showPlayerError("Rever indisponível", "Este programa não está disponível para rever.", false)
        return
    end if
    ' Formato nao suportado (-5): tenta uma vez o outro formato do Xtream (.m3u8 <-> .ts).
    if m.video.state = "error" and m.video.errorCode = -5 then
        ' TV sem H.265: tenta antes a versao HD/SD do mesmo canal.
        if m.hevcSupported <> true and isLivePlayback() then rememberUnsupportedVariant(m.top.contentTitle)
        if m.hevcSupported <> true and tryLowerQualityChannel() then return
        if tryAlternateFormat() then return
        m.hint.text = "Formato de vídeo não suportado por esta TV (provavelmente H.265/HEVC). Tente a versão HD ou SD do canal."
        showOsd()
        return
    end if
    ' Filme/episodio que ja estava tocando e caiu por erro de rede: reabre no mesmo ponto (ate 3 vezes).
    if not isLivePlayback() and m.video.state = "error" and m.lastGoodPos > 0 then
        if m.stallAttempts < 3 then
            m.stallAttempts = m.stallAttempts + 1
            m.lastProgressAt = m.stallClock.TotalSeconds()
            m.hint.text = "O sinal parou de chegar. Reconectando…"
            showOsd()
            ' Espera crescente (5, 10 e 15 s) para dar tempo de a internet voltar.
            m.retryTimer.duration = 5 * m.stallAttempts
            m.retryTimer.control = "start"
        else
            showStallError()
        end if
        return
    end if
    ' Canal que nunca abriu, ja tentado de novo uma vez: proxima fonte do mesmo canal.
    if isLivePlayback() and m.hasPlayed <> true and m.video.state = "error" and m.liveRetries >= 1 then
        if trySourceFallback() then return
    end if
    if isLivePlayback() and (m.video.state = "error" or m.video.state = "finished") and m.liveRetries < 3 then
        m.liveRetries = m.liveRetries + 1
        m.hint.text = "Reconectando ao canal… (" + safeTrim(str(m.liveRetries)) + "/3)"
        showOsd()
        ' Espera crescente (3, 6 e 9 s): uma queda curta de internet volta sozinha.
        ' Canal que ainda nao abriu: a 1a nova tentativa sai em 1,5 s (em geral e o
        ' servidor soltando a conexao anterior, nao queda de internet).
        m.retryTimer.duration = 3 * m.liveRetries
        if m.liveRetries = 1 and m.hasPlayed <> true then m.retryTimer.duration = 1.5
        m.retryTimer.control = "start"
        return
    end if
    if m.video.state = "playing" then
        telOnPlaying()
        m.hasPlayed = true
        m.openTimer.control = "stop"
        m.openAttempts = 0
        m.liveRetries = 0
        if isLivePlayback() and m.currentContent <> invalid then rememberWorkingLiveFormat(m.currentContent.url)
        ' Retomada depois de travamento: volta ao ponto em que o video parou.
        if m.pendingStallSeek <> invalid and m.pendingStallSeek > 0 then
            m.video.seek = m.pendingStallSeek
            m.pendingStallSeek = 0
        end if
        if m.qualityNotice <> invalid and m.qualityNotice <> "" then
            m.hint.text = m.qualityNotice
            m.qualityNotice = ""
            showOsd()
        end if
        m.controlLabels[1].text = "Pausar"
        updatePlayIcon()
        if m.shouldRestorePosition then
            m.video.seek = m.top.resumePosition
            m.shouldRestorePosition = false
            m.hint.text = "Retomando de onde você parou."
        end if
        if m.resumeNotice = true then
            m.resumeNotice = false
            m.hint.text = "Retomando de onde você parou."
        end if
        refreshTrackStatus()
        showOsd()
    else if m.video.state = "finished" then
        persistProgress(true)
        if m.top.nextEpisode <> invalid and m.top.nextEpisode.url <> invalid and m.top.nextEpisode.url <> "" then
            m.osdTimer.control = "stop"
            m.awaitingNextEpisode = true
            m.nextEpisodePanel.visible = true
            m.nextEpisodeTitle.visible = true
            m.nextEpisodeHint.visible = true
            m.nextEpisodeHint.text = "A seguir: " + m.top.nextEpisode.title + chr(10) + "OK iniciar agora  •  * cancelar"
            m.hint.text = "Próximo episódio em 6 segundos."
            showOsd()
            m.nextEpisodeTimer.control = "start"
            return
        end if
        m.hint.text = "Reprodução concluída."
        showOsd()
    else if m.video.state = "buffering" then
        m.hint.text = "Carregando stream…"
        ' Com a capa da abertura na tela, os controles esperam o primeiro quadro.
        if not m.openingCover.visible then showOsd()
    end if
    if m.video.state = "paused" then m.controlLabels[1].text = "Retomar"
    updatePlayIcon()
    if m.video.state = "error" then
        ' Ao vivo sem sucesso depois das 3 reconexoes: tela de erro com "Tentar".
        if isLivePlayback() then
            showStallError()
            return
        end if
        m.hint.text = "Não foi possível reproduzir este conteúdo (código " + safeTrim(str(m.video.errorCode)) + ")."
        showOsd()
    end if
end sub

sub onPositionChanged()
    ' Com os controles ocultos, nao redesenha a barra de tempo.
    if m.controls.visible then updateTimeline()
    updateSkipIntroHint()
    if m.video.position <> invalid and m.video.position - m.lastPersistedSecond >= 30 then persistProgress(false)
end sub

sub updateSkipIntroHint()
    if m.skipIntroAvailable <> true then return
    if m.video.position = invalid or m.top.skipIntroEnd <= 0 then return
    if m.video.position >= m.top.skipIntroEnd then
        m.skipIntroAvailable = false
        return
    end if
    m.hint.text = "*: pular abertura  •  OK: controles  •  Voltar: sair"
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false
    if m.errorPanel.visible then
        if key = "back" then
            hidePlayerError()
            stopPlayback()
            m.top.closeRequested = true
            return true
        end if
        if key = "OK" then
            if m.errorRetryAllowed then
                retryAfterStall()
            else
                hidePlayerError()
                stopPlayback()
                m.top.closeRequested = true
            end if
        end if
        return true
    end if
    if m.awaitingNextEpisode = true then
        if key = "OK" then
            requestNextEpisode()
            return true
        end if
        if key = "options" or key = "back" then
            cancelNextEpisode(true)
            return true
        end if
        return true
    end if
    ' Lista de qualidade aberta: Cima/Baixo escolhe, OK troca, Voltar fecha.
    if m.sourcePanelOpen = true then
        if key = "up" then
            moveSourceFocus(-1)
            return true
        end if
        if key = "down" then
            moveSourceFocus(1)
            return true
        end if
        if key = "OK" then
            pickSource()
            return true
        end if
        if key = "back" or key = "left" or key = "right" or key = "options" then
            closeSourcePanel()
            showOsd()
            return true
        end if
        closeSourcePanel()
    end if
    if key = "play" then
        togglePlayPause()
        return true
    end if
    if key = "rev" or key = "replay" or key = "fwd" then
        direction = 1
        if key <> "fwd" then direction = -1
        if hasTimeline() then
            stepTimeline(direction)
        else
            seekBy(direction * 10)
            showOsd()
        end if
        return true
    end if
    ' Android 2.17.30: com os controles na tela, Voltar primeiro fecha os controles;
    ' com a tela limpa, Voltar sai do player (ao vivo, volta direto a lista de canais).
    if key = "back" and m.controls.visible then
        hideOsd()
        return true
    end if
    if key = "back" then
        persistProgress(false)
        ' Ao vivo: o AppShell tenta encolher o video para a previa da TV ao Vivo
        ' (shrinkToPreview); se nao der, ele mesmo para a reproducao.
        if not (isLivePlayback() and m.catchupIndex < 0) then stopPlayback()
        m.top.closeRequested = true
        return true
    end if
    ' Barra de tempo (Android 2.17.48): em filmes e episodios, com a tela limpa
    ' ou com o foco na barra, ◀/▶ voltam e avancam direto, com aceleracao.
    if (key = "left" or key = "right") and hasTimeline() and (m.seekFocus or not m.controls.visible) then
        direction = 1
        if key = "left" then direction = -1
        stepTimeline(direction)
        return true
    end if
    if key = "up" and hasTimeline() and m.controls.visible and not m.seekFocus then
        setTimelineFocus(true)
        showOsd()
        return true
    end if
    if key = "down" and m.seekFocus then
        commitTimelineSeek()
        setTimelineFocus(false)
        showOsd()
        return true
    end if
    if key = "OK" and m.seekFocus and m.controls.visible then
        if m.seekTarget >= 0 then commitTimelineSeek() else togglePlayPause()
        showOsd()
        return true
    end if
    if key = "left" then
        m.selectedControl = neighbourControl(-1)
        updateControlFocus()
        showOsd()
        return true
    end if
    if key = "right" then
        m.selectedControl = neighbourControl(1)
        updateControlFocus()
        showOsd()
        return true
    end if
    if key = "up" and isLivePlayback() then
        switchLiveChannel(-1)
        return true
    end if
    if key = "down" and isLivePlayback() then
        switchLiveChannel(1)
        return true
    end if
    if key = "options" and m.skipIntroAvailable = true and m.video.position <> invalid and m.video.position < m.top.skipIntroEnd then
        m.video.seek = m.top.skipIntroEnd
        m.skipIntroAvailable = false
        m.hint.text = "Abertura pulada."
        showOsd()
        return true
    end if
    if key = "options" and isLivePlayback() then
        wasFavorite = m.top.liveFavorite = true
        m.top.favoriteRequested = { id: m.top.contentId, title: m.top.contentTitle, category: m.top.contentCategory }
        if wasFavorite then m.hint.text = "Removido dos favoritos" else m.hint.text = "Adicionado aos favoritos"
        showOsd()
        return true
    end if
    if key = "up" or key = "down" or key = "options" then
        showOsd()
        refreshTrackStatus()
        return true
    end if
    if key = "OK" then
        if m.osdBackground.visible then
            runSelectedControl()
        else
            showOsd()
        end if
        return true
    end if
    return false
end function

sub onNextEpisodeTimerFired()
    requestNextEpisode()
end sub

sub requestNextEpisode()
    if m.awaitingNextEpisode <> true then return
    m.nextEpisodeTimer.control = "stop"
    m.awaitingNextEpisode = false
    m.nextEpisodePanel.visible = false
    m.nextEpisodeTitle.visible = false
    m.nextEpisodeHint.visible = false
    if m.top.nextEpisode <> invalid then m.top.nextEpisodeRequested = m.top.nextEpisode
end sub

sub cancelNextEpisode(showMessage as Boolean)
    m.nextEpisodeTimer.control = "stop"
    m.awaitingNextEpisode = false
    m.nextEpisodePanel.visible = false
    m.nextEpisodeTitle.visible = false
    m.nextEpisodeHint.visible = false
    if showMessage then
        m.top.nextEpisode = invalid
        m.hint.text = "Próximo episódio cancelado."
        showOsd()
    end if
end sub

function handleKey(event as Object) as Boolean
    return onKeyEvent(event.key, event.press)
end function

' Prebuffer (player ainda escondido): conecta e bufferiza o canal em foco
' na TV ao Vivo. No OK do mesmo canal, onStreamChanged so da play.
sub onPrebufferUrl()
    if m.top.visible then return
    url = m.top.prebufferUrl
    if url = "" then
        if m.prebuffering then
            m.prebuffering = false
            m.video.control = "stop"
            m.video.content = invalid
        end if
        return
    end if
    liveUrl = preferredLiveUrl(url)
    content = CreateObject("roSGNode", "ContentNode")
    ElvDns_ApplyToContent(content, liveUrl)
    streamFormat = streamFormatForUrl(liveUrl)
    if streamFormat <> "" then content.streamFormat = streamFormat
    content.live = true
    m.prebufferSource = url
    m.prebufferContent = content
    m.prebufferFailed = false
    m.prebuffering = true
    m.prebufferClock.Mark()
    m.video.content = content
    m.video.control = "prebuffer"
end sub

' ---------- Previa da TV ao Vivo neste Video ----------
' A TV ao Vivo pede a previa aqui (previewUrl). O mesmo Video toca no quadro da
' previa; no OK (streamUrl igual) ele so cresce para a tela cheia e no Voltar
' encolhe de volta (shrinkToPreview), sem fechar e abrir outra conexao. Antes
' eram dois Video: listas de 1 tela esperavam 1,2 s o servidor soltar a previa.
sub onPreviewUrl()
    url = m.top.previewUrl
    if url = "" then
        if not m.previewing then return
        m.video.control = "stop"
        m.video.content = invalid
        exitPreviewLayout()
        m.previewSource = ""
        m.previewContent = invalid
        m.top.visible = false
        return
    end if
    ' Tela cheia em uso (nao previa): nao mexe.
    if m.top.visible and not m.previewing then return
    if m.previewing and m.previewSource = url and m.video.state <> "error" and m.video.state <> "stopped" then return
    m.zapTimer.control = "stop"
    m.zapIndex = -1
    m.retryTimer.control = "stop"
    m.stallTimer.control = "stop"
    m.openTimer.control = "stop"
    ' Canal ja bufferizado pelo prebuffer: aproveita a mesma conexao.
    reuse = m.prebuffering and not m.prebufferFailed and m.prebufferSource = url and m.prebufferContent <> invalid and m.prebufferClock.TotalSeconds() <= 25
    m.prebuffering = false
    if reuse then
        content = m.prebufferContent
    else
        liveUrl = preferredLiveUrl(url)
        content = CreateObject("roSGNode", "ContentNode")
        ElvDns_ApplyToContent(content, liveUrl)
        streamFormat = streamFormatForUrl(liveUrl)
        if streamFormat <> "" then content.streamFormat = streamFormat
        content.live = true
    end if
    m.prebufferContent = invalid
    m.previewSource = url
    m.previewContent = content
    enterPreviewLayout()
    if not reuse then m.video.content = content
    m.video.control = "play"
    m.top.previewState = "buffering"
end sub

' Volta da tela cheia do ao vivo para a TV ao Vivo: o video encolhe e segue
' tocando como previa. Devolve a URL do canal, ou "" se nao da (erro, rever...).
function shrinkToPreview(params = invalid as Dynamic) as String
    if not isLivePlayback() or m.catchupIndex >= 0 or m.errorPanel.visible then return ""
    state = m.video.state
    if state <> "playing" and state <> "buffering" and state <> "paused" then return ""
    if m.currentContent = invalid or m.top.streamUrl = "" then return ""
    m.zapTimer.control = "stop"
    m.zapIndex = -1
    m.retryTimer.control = "stop"
    m.stallTimer.control = "stop"
    m.openTimer.control = "stop"
    m.seekTimer.control = "stop"
    closeSourcePanel()
    hideOpeningCover()
    m.previewSource = m.top.streamUrl
    m.previewContent = m.currentContent
    enterPreviewLayout()
    if state = "paused" then m.video.control = "resume"
    m.top.previewState = state
    return m.previewSource
end function

sub enterPreviewLayout()
    m.previewing = true
    hideOsd()
    hidePlayerError()
    m.backdrop.visible = false
    m.video.translation = [1230, 104]
    m.video.width = 626
    m.video.height = 352
    m.previewBadge.visible = true
    m.top.previewActive = true
    m.top.visible = true
end sub

sub exitPreviewLayout()
    m.previewing = false
    m.previewBadge.visible = false
    m.video.translation = [0, 0]
    m.video.width = 1920
    m.video.height = 1080
    m.backdrop.visible = true
    m.top.previewActive = false
    ' A TV ao Vivo deixa de contar com a previa (virou tela cheia ou parou).
    m.top.previewState = "stopped"
end sub

sub onLiveQueueChanged()
    queue = m.top.liveQueue
    if queue = invalid then queue = []
    m.liveQueue = queue
end sub

function isLivePlayback() as Boolean
    if m.liveQueue = invalid then return false
    return m.liveQueue.count() > 0
end function

sub switchLiveChannel(delta as Integer)
    if not isLivePlayback() then return
    base = m.top.liveIndex
    if m.zapIndex >= 0 then base = m.zapIndex
    nextIndex = base + delta
    if nextIndex < 0 then nextIndex = 0
    if nextIndex > m.liveQueue.count() - 1 then nextIndex = m.liveQueue.count() - 1
    if nextIndex = base then
        m.hint.text = "Não há outro canal nesta direção."
        showOsd()
        return
    end if
    nextChannel = m.liveQueue[nextIndex]
    if nextChannel = invalid then return
    m.zapTimer.control = "stop"
    if nextIndex = m.top.liveIndex then
        ' Voltou ao canal que ja esta tocando: nada a abrir.
        m.zapIndex = -1
        m.title.text = m.top.contentTitle
        m.hint.text = "Voltar · Lista de canais"
        showOsd()
        return
    end if
    m.zapIndex = nextIndex
    title = nextChannel.title
    if nextChannel.group_title <> invalid then title = nextChannel.group_title
    if title = invalid then title = ""
    showOsd()
    m.title.text = title
    m.hint.text = "Abrindo canal…"
    m.zapTimer.control = "start"
end sub

' "[*] ♡ Favoritar" ao lado de "Trocar de canal" (coracao cheio quando ja e favorito).
sub renderFavoriteKey()
    if m.favKeyHint = invalid then return
    m.measure.font = m.zapHint.font
    m.measure.text = m.zapHint.text
    m.favKeyHint.translation = [139 + Int(m.measure.boundingRect().width) + 40, 958]
    if m.top.liveFavorite = true then
        m.favKeyHeart.uri = "pkg:/images/canvas/icon_heart_white.png"
        m.favKeyHeart.blendColor = "0xFF5A5FFF"
        m.favKeyLabel.text = "Tirar dos favoritos"
    else
        m.favKeyHeart.uri = "pkg:/images/canvas/icon_heart_outline.png"
        m.favKeyHeart.blendColor = "0xEEF2F8FF"
        m.favKeyLabel.text = "Favoritar"
    end if
end sub

sub onZapTimer()
    index = m.zapIndex
    m.zapIndex = -1
    if index < 0 or not isLivePlayback() or index >= m.liveQueue.count() then return
    nextChannel = m.liveQueue[index]
    if nextChannel = invalid then return
    m.top.channelRequested = { item: nextChannel, index: index }
end sub

' Numero mostrado no OSD: o canal escolhido no ▲/▼ enquanto ele ainda nao abriu.
function displayLiveIndex() as Integer
    if m.zapIndex <> invalid and m.zapIndex >= 0 then return m.zapIndex
    return m.top.liveIndex
end function

sub showOsd()
    m.osdBackground.visible = true
    m.title.visible = true
    m.hint.visible = true
    m.trackStatus.visible = true
    if isLivePlayback() then renderLiveGuide()
    ' A barra de tempo so faz sentido em filmes e episodios, nao em canal ao vivo.
    ' Canvas: ao vivo a barra mostra o programa atual (inicio, restante e fim).
    showTimeline = true
    m.top.findNode("timelineTrack").visible = showTimeline
    m.timelineProgress.visible = showTimeline
    m.timeLabel.visible = showTimeline
    m.timeCenter.visible = showTimeline
    if isLivePlayback() then m.seekFocus = false
    m.controls.visible = true
    updateTimeline()
    m.video.notificationInterval = 1
    m.controlFocus.visible = not m.seekFocus
    m.timelineKnob.visible = hasTimeline()
    refreshControlsHint()
    m.controls.visible = true
    m.topShade.visible = true
    m.bottomShade.visible = true
    m.backLabel.visible = true
    updateClockBadge()
    m.contentBadge.visible = true
    renderNowPlaying()
    m.trackPanel.visible = false
    m.trackPanelTitle.visible = false
    m.trackPanelValue.visible = false
    if m.awaitingNextEpisode = true then
        m.nextEpisodePanel.visible = true
        m.nextEpisodeTitle.visible = true
        m.nextEpisodeHint.visible = true
    end if
    for each label in m.controlLabels
        label.visible = true
    end for
    for each pill in m.pillBackgrounds
        pill.visible = true
    end for
    ' 6o controle so ao vivo com mais de uma fonte do mesmo canal.
    many = hasSources()
    m.controlLabels[5].visible = many
    m.pillBackgrounds[5].visible = many
    applyLiveLayout()
    updateControlFocus()
    if m.video.state = "playing" then m.osdTimer.control = "start"
end sub

' Redesign autoral: ao vivo sem -10s, Pausar e +10s; a dica "Trocar de canal"
' lembra que ▲/▼ trocam de canal. Rever programa mantém todos os controles.
function liveNoSeek() as Boolean
    return isLivePlayback() and m.catchupIndex < 0
end function

function firstControl() as Integer
    if liveNoSeek() then return 3
    return 0
end function

' Canvas: esquerda play, -10 e +10 redondos (75 px); direita Audio, Legendas
' e Fonte alinhados a margem (1839).
function controlX(index as Integer) as Integer
    if index = 1 then return 81
    if index = 0 then return 168
    if index = 2 then return 255
    right = 1839
    order = [3, 4]
    if hasSources() then order.push(5)
    for position = order.count() - 1 to 0 step -1
        key = order[position]
        right = right - pillWidth(key)
        if key = index then return right
        right = right - 12
    end for
    return right
end function

function pillWidth(index as Integer) as Integer
    if index = 3 then return 160
    if index = 4 then return 196
    if index = 5 then return 210
    return 75
end function

function controlY(index as Integer) as Integer
    if liveNoSeek() then return 958
    if index < 3 then return 947
    return 953
end function

' Ordem na tela (esquerda para a direita).
function controlOrder() as Object
    order = [1, 0, 2, 3, 4]
    if liveNoSeek() then order = [3, 4]
    if hasSources() then order.push(5)
    return order
end function

function neighbourControl(direction as Integer) as Integer
    order = controlOrder()
    position = -1
    for index = 0 to order.count() - 1
        if order[index] = m.selectedControl then position = index
    end for
    if position < 0 then return order[0]
    position = position + direction
    if position < 0 then position = 0
    if position > order.count() - 1 then position = order.count() - 1
    return order[position]
end function

sub applyLiveLayout()
    live = liveNoSeek()
    shown = m.controls.visible
    m.zapHint.visible = live and shown
    m.zapKeys.visible = live and shown
    m.zapArrows.visible = live and shown
    m.favKeyHint.visible = live and shown
    if live and shown then renderFavoriteKey()
    for index = 0 to 5
        label = m.controlLabels[index]
        pill = m.pillBackgrounds[index]
        icon = m.controlIcons[index]
        if index < 3 and live then
            label.visible = false
            pill.visible = false
            icon.visible = false
        else
            x = controlX(index)
            y = controlY(index)
            if index < 3 then
                ' Redondo: so o icone (texto so quando o video falhou).
                pill.translation = [x, y]
                label.translation = [x, y]
                label.width = 75
                label.height = 75
                icon.translation = [x + 21, y + 21]
                failed = m.video.state = "error"
                icon.visible = shown and not failed
                label.color = "0xEEF2F8FF"
                if failed then label.opacity = 1 else label.opacity = 0
            else
                w = pillWidth(index)
                pill.translation = [x, y]
                pill.width = w
                pill.height = 64
                icon.translation = [x + 20, y + 19]
                icon.visible = shown and label.visible
                label.translation = [x + 58, y]
                label.width = w - 70
                label.height = 64
            end if
        end if
    end for
    updatePlayIcon()
    if hasSources() then m.sourcePanel.translation = [controlX(5) + 210 - 400 - 944, 0] else m.sourcePanel.translation = [0, 0]
    if m.selectedControl < firstControl() then m.selectedControl = firstControl()
    ' Posicoes do texto do canvas (ao vivo um pouco mais acima).
    if live then
        m.nowPlayingLabel.translation = [m.nowPlayingLabel.translation[0], 721]
        m.liveDot.translation = [81, 730]
        m.liveWord.translation = [100, 721]
        m.title.translation = [81, 761]
        m.timelineTrack.translation = [81, 882]
        m.timelineProgress.translation = [81, 882]
        m.timeLabel.translation = [81, 900]
        m.timeCenter.translation = [660, 900]
        m.trackStatus.translation = [1239, 900]
        m.timeLabel.font = m.fontTimeLive
        m.timeLabel.color = "0x8C97A8FF"
    else
        m.nowPlayingLabel.translation = [81, 749]
        m.title.translation = [81, 786]
        m.timelineTrack.translation = [81, 874]
        m.timelineProgress.translation = [81, 874]
        m.timeLabel.translation = [81, 895]
        m.timeCenter.translation = [660, 895]
        m.trackStatus.translation = [1239, 895]
        m.timeLabel.font = m.fontTimeFilm
        m.timeLabel.color = "0xEEF2F8FF"
    end if
end sub

' Play/pausa como icone; erro mostra "Tentar".
sub updatePlayIcon()
    if m.controlIcons = invalid then return
    if m.controlLabels[1].text = "Retomar" then
        m.controlIcons[1].uri = "pkg:/images/canvas/icon_play.png"
    else
        m.controlIcons[1].uri = "pkg:/images/canvas/icon_pause.png"
    end if
    if m.video.state = "error" then m.controlLabels[1].text = "Tentar"
end sub

' "● Ao vivo  101 · Categoria" ou "Filme · Categoria".
sub renderNowPlaying()
    category = ""
    if m.top.contentCategory <> invalid then category = safeTrim(m.top.contentCategory)
    if isLivePlayback() then
        m.liveDot.visible = true
        m.liveWord.visible = true
        m.measure.font = m.liveWord.font
        m.measure.text = m.liveWord.text
        x = 100 + Int(m.measure.boundingRect().width) + 14
        parts = []
        if m.liveQueue <> invalid and m.liveQueue.count() > 0 and displayLiveIndex() >= 0 then parts.push((displayLiveIndex() + 1).ToStr())
        if category <> "" then parts.push(category)
        m.nowPlayingLabel.text = joinParts(parts)
        m.nowPlayingLabel.translation = [x, 721]
    else
        m.liveDot.visible = false
        m.liveWord.visible = false
        kind = "Filme"
        if m.top.nextEpisode <> invalid or instr(1, safeTrim(m.top.contentId), ":episode:") > 0 then kind = "Episódio"
        parts = [kind]
        if category <> "" then parts.push(category)
        m.nowPlayingLabel.text = joinParts(parts)
        m.nowPlayingLabel.translation = [81, 749]
    end if
    m.nowPlayingLabel.visible = true
end sub

function joinParts(parts as Object) as String
    text = ""
    for each part in parts
        if text <> "" then text = text + " · "
        text = text + part
    end for
    return text
end function

sub onOsdTimerFired()
    if m.video.state = "playing" and m.sourcePanelOpen <> true then hideOsd()
end sub

sub hideOsd()
    closeSourcePanel()
    m.osdTimer.control = "stop"
    commitTimelineSeek()
    setTimelineFocus(false)
    m.timelineKnob.visible = false
    if m.positionInterval <> invalid then m.video.notificationInterval = m.positionInterval
    m.osdBackground.visible = false
    m.title.visible = false
    m.hint.visible = false
    m.trackStatus.visible = false
    m.liveGuideLabel.visible = false
    m.top.findNode("timelineTrack").visible = false
    m.timelineProgress.visible = false
    m.timeLabel.visible = false
    m.controlFocus.visible = false
    m.controls.visible = false
    m.topShade.visible = false
    m.bottomShade.visible = false
    m.backLabel.visible = false
    m.contentBadge.visible = false
    m.nowPlayingLabel.visible = false
    m.trackPanel.visible = false
    m.trackPanelTitle.visible = false
    m.trackPanelValue.visible = false
    m.nextEpisodePanel.visible = false
    m.nextEpisodeTitle.visible = false
    m.nextEpisodeHint.visible = false
    for each label in m.controlLabels
        label.visible = false
    end for
    for each pill in m.pillBackgrounds
        pill.visible = false
    end for
    if m.favKeyHint <> invalid then m.favKeyHint.visible = false
    if m.zapHint <> invalid then
        m.zapHint.visible = false
        m.zapKeys.visible = false
        m.zapArrows.visible = false
    end if
    m.liveNextLabel.visible = false
    m.timeCenter.visible = false
    m.liveDot.visible = false
    m.liveWord.visible = false
    m.roundFocus.visible = false
    for each icon in m.controlIcons
        icon.visible = false
    end for
end sub

sub updateControlFocus()
    ' Pilula branca no controle selecionado, com texto escuro.
    if m.selectedControl > lastControl() then m.selectedControl = lastControl()
    if m.selectedControl < firstControl() then m.selectedControl = firstControl()
    index = m.selectedControl
    if index < 3 then
        m.roundFocus.translation = [controlX(index), controlY(index)]
        m.roundFocus.visible = m.controls.visible and not m.seekFocus
        m.controlFocus.visible = false
    else
        m.roundFocus.visible = false
        m.controlFocus.translation = [controlX(index), controlY(index)]
        m.controlFocus.width = pillWidth(index)
        m.controlFocus.height = 64
        m.controlFocus.visible = m.controls.visible and not m.seekFocus
    end if
    for index = 0 to m.controlLabels.count() - 1
        if index = m.selectedControl then
            m.controlLabels[index].color = "0xEEF2F8FF"
        else
            m.controlLabels[index].color = "0xEEF2F8FF"
        end if
    end for
    refreshTrackStatus()
end sub

sub runSelectedControl()
    if m.selectedControl = 0 then
        seekBy(-10)
    else if m.selectedControl = 1 then
        if m.video.state = "playing" then
            m.video.control = "pause"
        else if m.video.state = "paused" then
            m.video.control = "resume"
        else if m.video.state = "error" then
            m.video.control = "retry"
            m.hint.text = "Tentando reconectar ao stream…"
        end if
    else if m.selectedControl = 2 then
        seekBy(10)
    else if m.selectedControl = 3 then
        cycleAudioTrack()
    else if m.selectedControl = 4 then
        cycleSubtitleTrack()
    else if m.selectedControl = 5 then
        openSourcePanel()
        return
    end if
    showOsd()
end sub

sub seekBy(delta as Integer)
    if m.video.position = invalid or m.video.duration = invalid or m.video.duration <= 0 then
        m.hint.text = "Avanço não disponível neste stream ao vivo."
        return
    end if
    destination = m.video.position + delta
    if destination < 0 then destination = 0
    if destination > m.video.duration then destination = m.video.duration
    m.video.seek = destination
end sub

sub cycleAudioTrack()
    tracks = m.video.availableAudioTracks
    if tracks = invalid or tracks.count() < 2 then
        m.hint.text = "Não há outra faixa de áudio neste stream."
        return
    end if
    nextIndex = trackIndex(tracks, m.video.audioTrack, "Track") + 1
    if nextIndex >= tracks.count() then nextIndex = 0
    m.video.audioTrack = tracks[nextIndex].Track
    m.hint.text = "Faixa de áudio atualizada."
    refreshTrackStatus()
end sub

sub cycleSubtitleTrack()
    tracks = m.video.availableSubtitleTracks
    if tracks = invalid or tracks.count() = 0 then
        m.hint.text = "Não há legendas neste stream."
        return
    end if
    selectedIndex = trackIndex(tracks, m.video.subtitleTrack, "TrackName")
    if m.subtitlesDisabled <> true and selectedIndex >= tracks.count() - 1 then
        m.video.globalCaptionMode = "Off"
        m.video.subtitleTrack = ""
        m.subtitlesDisabled = true
        m.hint.text = "Legendas desativadas."
        refreshTrackStatus()
        return
    end if
    nextIndex = selectedIndex + 1
    if nextIndex >= tracks.count() then nextIndex = 0
    m.video.subtitleTrack = tracks[nextIndex].TrackName
    m.video.globalCaptionMode = "On"
    m.subtitlesDisabled = false
    m.hint.text = "Legenda atualizada."
    refreshTrackStatus()
end sub

function trackIndex(tracks as Object, selected as String, key as String) as Integer
    for index = 0 to tracks.count() - 1
        if tracks[index][key] = selected then return index
    end for
    return -1
end function

sub refreshTrackStatus()
    audioText = "Áudio: automático"
    subtitlesText = "Legendas: automático"
    if m.video.audioTrack <> invalid and m.video.audioTrack <> "" then audioText = "Áudio: " + m.video.audioTrack
    if m.subtitlesDisabled = true then
        subtitlesText = "Legendas: desativadas"
    else if m.video.subtitleTrack <> invalid and m.video.subtitleTrack <> "" then
        subtitlesText = "Legendas: " + m.video.subtitleTrack
    end if
    updateTrackPanel(audioText, subtitlesText)
end sub

sub updateTrackPanel(audioText as String, subtitlesText as String)
    if m.selectedControl = 3 then
        m.trackPanelTitle.text = "Áudio"
        m.trackPanelValue.text = audioText
    else if m.selectedControl = 4 then
        m.trackPanelTitle.text = "Legendas"
        m.trackPanelValue.text = subtitlesText
    else
        m.trackPanelTitle.text = "Áudio e legendas"
        m.trackPanelValue.text = audioText + "  •  " + subtitlesText
    end if
end sub

sub updateTimeline()
    if isLivePlayback() and m.catchupIndex < 0 then
        updateLiveTimes()
        return
    end if
    if m.video.position = invalid or m.video.duration = invalid or m.video.duration <= 0 then
        m.timelineProgress.width = 0
        m.timeLabel.text = "Transmissão ao vivo"
        m.timeCenter.text = ""
        m.trackStatus.text = ""
        return
    end if
    position = m.video.position
    ' Salto ainda nao aplicado: a barra mostra o ponto de destino.
    if m.seekTarget >= 0 then position = m.seekTarget
    percentage = position / m.video.duration
    if percentage < 0 then percentage = 0
    if percentage > 1 then percentage = 1
    m.timelineProgress.width = int(1758 * percentage)
    m.timelineKnob.translation = [70 + int(1758 * percentage), m.timelineTrack.translation[1] - 8]
    m.timeLabel.text = formatTime(position)
    m.timeCenter.text = ""
    remaining = int(m.video.duration - position)
    if remaining < 0 then remaining = 0
    ends = CreateObject("roDateTime")
    m.trackStatus.text = "Termina às " + clockAt(ends.AsSeconds() + remaining) + " · −" + formatTime(remaining)
    if m.contentBadge.visible then updateClockBadge()
end sub

' Ao vivo: inicio e fim do programa, "N min restantes" e a barra do programa.
sub updateLiveTimes()
    guideNow = liveGuideNow()
    programme = guideNow.now
    if m.zapIndex >= 0 then programme = invalid
    if programme = invalid or programme.startSec = invalid or programme.stopSec = invalid or programme.stopSec <= programme.startSec then
        m.timelineProgress.width = 0
        m.timeLabel.text = ""
        m.timeCenter.text = "Transmissão ao vivo"
        m.trackStatus.text = ""
        return
    end if
    now = serverNowSeconds()
    total = programme.stopSec - programme.startSec
    elapsed = now - programme.startSec
    if elapsed < 0 then elapsed = 0
    if elapsed > total then elapsed = total
    m.timelineProgress.width = int(1758 * elapsed / total)
    m.timeLabel.text = clockAt(programme.startSec)
    m.trackStatus.text = clockAt(programme.stopSec)
    minutes = int((total - elapsed + 59) / 60)
    m.timeCenter.text = minutes.ToStr() + " min restantes"
end sub

' ---- Barra de tempo com foco (Android 2.17.48) -------------------------------
' Passo de 10 s; apertando seguido (ate 0,7 s entre toques) vira x3 a partir do
' 4o toque e x6 a partir do 7o. Os toques se acumulam num destino e o salto e
' aplicado uma vez, 0,6 s depois do ultimo toque (um seek por toque faria o
' Roku bufferizar a cada passo).
function hasTimeline() as Boolean
    if isLivePlayback() then return false
    if m.errorPanel.visible then return false
    return m.video.duration <> invalid and m.video.duration > 0 and m.video.position <> invalid
end function

function timelineStepSeconds(presses as Integer) as Integer
    multiplier = 1
    if presses >= 7 then
        multiplier = 6
    else if presses >= 4 then
        multiplier = 3
    end if
    return 10 * multiplier
end function

sub stepTimeline(direction as Integer)
    elapsed = m.seekClock.TotalMilliseconds()
    ' Trocar de direcao recomeca no passo menor (para corrigir o ponto com precisao).
    if m.seekPresses > 0 and elapsed <= 700 and direction = m.seekDirection then m.seekPresses = m.seekPresses + 1 else m.seekPresses = 1
    m.seekDirection = direction
    m.seekClock.Mark()
    if m.seekTarget < 0 then m.seekTarget = m.video.position
    target = m.seekTarget + direction * timelineStepSeconds(m.seekPresses)
    limit = m.video.duration - 1
    if target > limit then target = limit
    if target < 0 then target = 0
    m.seekTarget = target
    setTimelineFocus(true)
    showOsd()
    m.seekTimer.control = "stop"
    m.seekTimer.control = "start"
end sub

sub onSeekTimerFired()
    commitTimelineSeek()
end sub

sub commitTimelineSeek()
    m.seekTimer.control = "stop"
    if m.seekTarget < 0 then return
    target = m.seekTarget
    m.seekTarget = -1
    m.video.seek = target
    if m.controls.visible then updateTimeline()
end sub

sub setTimelineFocus(focused as Boolean)
    m.seekFocus = focused
    m.controlFocus.visible = false
    m.roundFocus.visible = false
    if m.controls.visible and not focused then updateControlFocus()
    m.timelineKnob.visible = m.controls.visible and focused
    m.timelineTrack.height = 6
    m.timelineProgress.height = 6
    ' Canvas: a bolinha da barra fica sempre visivel nos filmes.
    m.timelineKnob.visible = m.controls.visible and hasTimeline()
    if focused then m.timelineTrack.color = "0xEEF2F838" else m.timelineTrack.color = "0xEEF2F829"
    refreshControlsHint()
end sub

sub refreshControlsHint()
    if m.seekFocus then
        m.controls.text = "←/→ voltar e avançar   •   Baixo: botões"
    else if not isLivePlayback() then
        m.controls.text = "←/→ selecionar   •   Cima: barra de tempo   •   OK confirmar"
    else
        m.controls.text = "←/→ selecionar   •   OK confirmar"
    end if
end sub

function formatTime(value as Dynamic) as String
    seconds = int(value)
    hours = int(seconds / 3600)
    minutes = int((seconds mod 3600) / 60)
    remaining = seconds mod 60
    if hours > 0 then return twoDigits(hours) + ":" + twoDigits(minutes) + ":" + twoDigits(remaining)
    return twoDigits(minutes) + ":" + twoDigits(remaining)
end function

function twoDigits(value as Integer) as String
    if value < 10 then return "0" + safeTrim(str(value))
    return safeTrim(str(value))
end function

sub persistProgress(completed as Boolean)
    if m.top.persistEnabled <> true then return
    if m.top.contentId = "" or m.video.position = invalid then return
    if m.video.duration <> invalid and m.video.duration > 0 and m.video.position / m.video.duration >= 0.95 then completed = true
    item = { id: m.top.contentId, title: m.top.contentTitle, category: m.top.contentCategory, progress_seconds: int(m.video.position), duration_seconds: 0, completed: completed, updated_at: CreateObject("roDateTime").ToISOString() }
    if m.video.duration <> invalid then item.duration_seconds = int(m.video.duration)
    ' Campos para recriar o filme depois, mesmo sem a categoria dele carregada.
    source = m.top.contentItem
    if source <> invalid and source.id = m.top.contentId then
        for each field in ["type", "stream_id", "series_id", "stream_url", "logo", "tvg_id"]
            if source[field] <> invalid then item[field] = source[field]
        end for
    end if
    state = loadLocalState()
    if not isLivePlayback() then
        if completed then
            state.continue_watching = removeLocalItem(state.continue_watching, item.id)
        else
            state.continue_watching = upsertLocalItem(state.continue_watching, item)
        end if
    end if
    state.history = upsertLocalItem(state.history, item)
    saveLocalState(state)
    m.lastPersistedSecond = int(m.video.position)
end sub


sub togglePlayPause()
    if m.video.state = "playing" then
        m.video.control = "pause"
    else if m.video.state = "paused" then
        m.video.control = "resume"
    else if m.video.state = "error" then
        m.video.control = "retry"
    end if
    showOsd()
end sub

sub onRetryTimer()
    if m.currentContent = invalid then return
    if not isLivePlayback() then
        reopenCurrentContent()
        return
    end if
    m.telReopening = true
    m.telLoadAt = m.telClock.TotalMilliseconds()
    m.video.control = "stop"
    m.video.content = m.currentContent
    m.video.control = "play"
    armOpenTimeout()
end sub

sub stopPlayback()
    if m.previewing then
        exitPreviewLayout()
        m.previewSource = ""
        m.previewContent = invalid
    end if
    m.zapTimer.control = "stop"
    m.zapIndex = -1
    m.retryTimer.control = "stop"
    m.stallTimer.control = "stop"
    m.openTimer.control = "stop"
    m.awaitingNextEpisode = false
    hideOpeningCover()
    m.video.control = "stop"
end sub

function tryAlternateFormat() as Boolean
    if m.formatFallbackTried = true or m.currentContent = invalid then return false
    ' Ao vivo com formato escolhido a mao (HLS ou TS): a escolha vence, sem trocar sozinho.
    if isLivePlayback() and liveFormatPreference() <> "auto" then return false
    url = m.currentContent.url
    lower = lcase(url)
    alternate = ""
    alternateFormat = ""
    if right(lower, 5) = ".m3u8" then
        alternate = left(url, len(url) - 5) + ".ts"
        alternateFormat = "ts"
    else if right(lower, 3) = ".ts" then
        alternate = left(url, len(url) - 3) + ".m3u8"
        alternateFormat = "hls"
    end if
    if alternate = "" then return false
    m.formatFallbackTried = true
    telEvent("format_switch", 0, m.liveRetries + m.openAttempts, "para " + alternateFormat)
    m.telReopening = true
    content = CreateObject("roSGNode", "ContentNode")
    content.url = alternate
    if m.currentContent.HttpHeaders <> invalid and m.currentContent.HttpHeaders.count() > 0 then content.HttpHeaders = m.currentContent.HttpHeaders
    content.title = m.currentContent.title
    content.streamFormat = alternateFormat
    content.live = m.currentContent.live
    ' Mantem o ponto de inicio ao trocar de formato.
    if m.currentContent.PlayStart <> invalid and m.currentContent.PlayStart > 0 then content.PlayStart = m.currentContent.PlayStart
    m.currentContent = content
    m.hint.text = "Tentando outro formato de vídeo…"
    showOsd()
    m.video.control = "stop"
    m.video.content = content
    m.video.control = "play"
    armOpenTimeout()
    return true
end function

sub logCodecSupport()
    check = CreateObject("roDeviceInfo").CanDecodeVideo({ Codec: "hevc" })
    m.hevcSupported = (check <> invalid and check.result = true)
end sub

function shouldSkipHevcVariant(title as String) as Boolean
    if title = "" then return false
    if CreateObject("roRegex", "h\.?265|hevc|\b(4k|uhd)\b", "i").IsMatch(title) then return true
    return unsupportedVariants().DoesExist(lcase(safeTrim(title)))
end function

function unsupportedVariants() as Object
    if m.unsupportedVariants <> invalid then return m.unsupportedVariants
    m.unsupportedVariants = {}
    raw = CreateObject("roRegistrySection", "ELVANOQPlay").Read("unsupported_variants")
    if raw <> "" then
        parsed = ParseJson(raw)
        if type(parsed) = "roArray" then
            for each name in parsed
                if type(name) = "roString" or type(name) = "String" then m.unsupportedVariants[name] = true
            end for
        end if
    end if
    return m.unsupportedVariants
end function

' Guarda (no maximo 120) os canais que falharam por codec, para pular direto na proxima vez.
sub rememberUnsupportedVariant(title as String)
    key = lcase(safeTrim(title))
    if key = "" then return
    known = unsupportedVariants()
    if known.DoesExist(key) then return
    known[key] = true
    names = known.Keys()
    while names.count() > 120
        names.Shift()
    end while
    section = CreateObject("roRegistrySection", "ELVANOQPlay")
    section.Write("unsupported_variants", FormatJson(names))
    section.Flush()
end sub

' Procura na lista atual o mesmo canal em HD (ou SD) e pede a troca.
function tryLowerQualityChannel() as Boolean
    if not isLivePlayback() then return false
    ' Linha agrupada (ChannelGroups): as outras qualidades estao nas fontes.
    if hasSources() then return tryLowerQualitySource()
    queue = m.liveQueue
    if queue = invalid or queue.count() < 2 then return false
    if m.qualityTried = invalid then m.qualityTried = {}
    current = queue[m.top.liveIndex]
    if current = invalid or current.title = invalid then return false
    m.qualityTried[safeTrim(m.top.liveIndex)] = true
    baseName = channelBaseName(current.title)
    if baseName = "" then return false
    for each wanted in ["hd", "sd", ""]
        for index = 0 to queue.count() - 1
            if m.qualityTried[safeTrim(index)] <> true then
                candidate = queue[index]
                if candidate <> invalid and candidate.title <> invalid then
                    if channelBaseName(candidate.title) = baseName and channelQuality(candidate.title) = wanted then
                        m.qualityTried[safeTrim(index)] = true
                        m.qualityFallbackPending = true
                        telEvent("source_switch", 0, 0, "sem H.265: " + candidate.title)
                        m.top.channelRequested = { item: candidate, index: index }
                        m.qualityNotice = "Versão " + channelQualityLabel(current.title) + " não suportada nesta TV. Exibindo " + candidate.title + "."
                        return true
                    end if
                end if
            end if
        end for
    end for
    return false
end function

' ---------- Fontes do mesmo canal (ChannelGroups, Android 2.17.75) ----------
function currentSources() as Dynamic
    queue = m.liveQueue
    if queue = invalid or m.top.liveIndex < 0 or m.top.liveIndex >= queue.count() then return invalid
    row = queue[m.top.liveIndex]
    if row = invalid or row.sources = invalid or row.sources.count() < 2 then return invalid
    if not channelRowHasId(row, m.top.contentId) then return invalid
    return row.sources
end function

function hasSources() as Boolean
    return isLivePlayback() and m.catchupIndex < 0 and currentSources() <> invalid
end function

function lastControl() as Integer
    if hasSources() then return 5
    return 4
end function

function currentSourceIndex(sources as Object) as Integer
    for index = 0 to sources.count() - 1
        if sources[index].id = m.top.contentId then return index
    end for
    return 0
end function

' Botao Fonte: "FHD 1/3" (qualidade da fonte atual e posicao).
sub renderSourceControl()
    sources = currentSources()
    if sources = invalid then
        m.controlLabels[5].text = "Fonte"
        return
    end if
    labels = channelSourceLabels(sources)
    index = currentSourceIndex(sources)
    m.controlLabels[5].text = labels[index] + " " + safeTrim(str(index + 1)) + "/" + safeTrim(str(sources.count()))
end sub

sub openSourcePanel()
    sources = currentSources()
    if sources = invalid then return
    m.sourcePanelOpen = true
    m.sourceFocus = currentSourceIndex(sources)
    renderSourcePanel()
    m.sourcePanel.visible = true
    showOsd()
    m.osdTimer.control = "stop"
    m.controls.text = "↑/↓ escolher   •   OK trocar   •   Voltar fechar"
end sub

sub closeSourcePanel()
    if m.sourcePanelOpen <> true then return
    m.sourcePanelOpen = false
    m.sourcePanel.visible = false
    refreshControlsHint()
end sub

sub moveSourceFocus(delta as Integer)
    sources = currentSources()
    if sources = invalid then
        closeSourcePanel()
        return
    end if
    m.sourceFocus = m.sourceFocus + delta
    if m.sourceFocus < 0 then m.sourceFocus = 0
    if m.sourceFocus > sources.count() - 1 then m.sourceFocus = sources.count() - 1
    renderSourcePanel()
end sub

' Ate 7 linhas visiveis; a janela acompanha o foco em listas maiores.
sub renderSourcePanel()
    sources = currentSources()
    if sources = invalid then return
    labels = channelSourceLabels(sources)
    current = currentSourceIndex(sources)
    total = sources.count()
    visibleCount = total
    if visibleCount > 7 then visibleCount = 7
    firstIndex = m.sourceFocus - 3
    if firstIndex > total - visibleCount then firstIndex = total - visibleCount
    if firstIndex < 0 then firstIndex = 0
    panelHeight = 75 + visibleCount * 72
    panelY = 930 - panelHeight
    m.sourcePanelBg.height = panelHeight
    m.sourcePanelBg.translation = [944, panelY]
    m.sourcePanelTitle.translation = [976, panelY + 22]
    for j = 0 to 6
        row = m.sourceRows[j]
        tagBg = m.sourceTagBgs[j]
        tag = m.sourceTags[j]
        if j < visibleCount then
            i = firstIndex + j
            rowY = panelY + 63 + j * 72
            row.translation = [980, rowY]
            row.text = labels[i]
            row.visible = true
            focused = (i = m.sourceFocus)
            if focused then
                row.color = "0xEEF2F8FF"
                m.sourceRowFocus.translation = [960, rowY]
            else
                row.color = "0xB8C1CEFF"
            end if
            isCurrent = (i = current)
            tagBg.visible = isCurrent
            tag.visible = isCurrent
            if isCurrent then
                tagBg.translation = [1224, rowY + 16]
                tag.translation = [1224, rowY + 16]
                if focused then
                    tagBg.color = "0x00000000"
                    tag.color = "0x7FB2FFFF"
                else
                    tagBg.color = "0x7FB2FF29"
                    tag.color = "0x7FB2FFFF"
                end if
            end if
        else
            row.visible = false
            tagBg.visible = false
            tag.visible = false
        end if
    end for
end sub

sub pickSource()
    sources = currentSources()
    index = m.sourceFocus
    closeSourcePanel()
    if sources = invalid then return
    if index = currentSourceIndex(sources) then
        showOsd()
        return
    end if
    m.top.channelRequested = { item: sources[index], index: m.top.liveIndex }
end sub

function trySourceFallback() as Boolean
    sources = currentSources()
    if sources = invalid then return false
    if m.sourceTried = invalid then m.sourceTried = {}
    m.sourceTried[safeTrim(m.top.contentId)] = true
    nextSource = nextUntriedSource(sources, m.top.contentId, m.sourceTried)
    if nextSource = invalid then return false
    m.sourceTried[safeTrim(nextSource.id)] = true
    if nextSource.title <> invalid then telEvent("source_switch", 0, m.liveRetries, nextSource.title) else telEvent("source_switch", 0, m.liveRetries, "")
    m.sourcePending = true
    m.hint.text = "Esta fonte não abriu. Tentando outra fonte…"
    showOsd()
    m.top.channelRequested = { item: nextSource, index: m.top.liveIndex }
    return true
end function

' TV sem H.265: procura HD, depois SD, depois qualquer outra entre as fontes.
function tryLowerQualitySource() as Boolean
    sources = currentSources()
    if m.sourceTried = invalid then m.sourceTried = {}
    m.sourceTried[safeTrim(m.top.contentId)] = true
    current = invalid
    for each source in sources
        if source.id = m.top.contentId then current = source
    end for
    for each wanted in ["hd", "sd", ""]
        for each candidate in sources
            if m.sourceTried[safeTrim(candidate.id)] <> true and candidate.title <> invalid and channelQuality(candidate.title) = wanted then
                m.sourceTried[safeTrim(candidate.id)] = true
                m.sourcePending = true
                telEvent("source_switch", 0, 0, "sem H.265: " + candidate.title)
                if current <> invalid then m.qualityNotice = "Versão " + channelQualityLabel(current.title) + " não suportada nesta TV. Exibindo " + candidate.title + "."
                m.top.channelRequested = { item: candidate, index: m.top.liveIndex }
                return true
            end if
        end for
    end for
    return false
end function

function channelBaseName(title as String) as String
    tags = CreateObject("roRegex", "\[[^\]]*\]|\([^\)]*\)|\b(fhd|uhd|4k|hd|sd|h\.?265|h\.?264|hevc|60fps)\b", "i")
    cleaned = lcase(tags.ReplaceAll(title, " "))
    spaces = CreateObject("roRegex", "[^a-z0-9]+", "i")
    return safeTrim(spaces.ReplaceAll(cleaned, " "))
end function

function channelQuality(title as String) as String
    lower = lcase(title)
    if CreateObject("roRegex", "\b(fhd|uhd|4k)\b|h\.?265|hevc", "i").IsMatch(lower) then return "fhd"
    if CreateObject("roRegex", "\bhd\b", "i").IsMatch(lower) then return "hd"
    if CreateObject("roRegex", "\bsd\b", "i").IsMatch(lower) then return "sd"
    return ""
end function

function channelQualityLabel(title as String) as String
    quality = channelQuality(title)
    if quality = "fhd" then return "FHD"
    if quality = "hd" then return "HD"
    if quality = "sd" then return "SD"
    return "original"
end function

function playbackBadge() as String
    if isLivePlayback() then return "Ao vivo"
    if m.top.nextEpisode <> invalid then return "Episódio"
    return "Reproduzindo"
end function

' ---------- Retomada automatica quando o video trava ----------
' A cada 4 s confere se a posicao avancou. Sem avanco por 12 s (ao vivo) ou 20 s
' (filme/episodio) com o video carregando ou tocando, reabre o mesmo conteudo.
' Pausa do usuario e o player escondido nao contam. No maximo 3 tentativas seguidas.

sub resetStallWatch()
    m.stallTimer.control = "stop"
    m.openTimer.control = "stop"
    m.openAttempts = 0
    m.stallAttempts = 0
    m.lastProgressPos = -1
    m.lastGoodPos = 0
    m.stallArmed = false
    m.lastProgressAt = m.stallClock.TotalSeconds()
    m.pendingStallSeek = 0
end sub

sub onStallTick()
    now = m.stallClock.TotalSeconds()
    if m.top.visible <> true or m.currentContent = invalid or m.errorPanel.visible then
        m.lastProgressAt = now
        return
    end if
    state = m.video.state
    if state <> "buffering" and state <> "playing" then
        m.lastProgressAt = now
        return
    end if
    position = 0
    if m.video.position <> invalid then position = m.video.position
    ' Primeira leitura depois de abrir/reabrir: so marca a referencia.
    if m.lastProgressPos < 0 then
        m.lastProgressPos = position
        return
    end if
    ' Ao vivo a posicao pode recuar quando o servidor reposiciona a janela HLS:
    ' qualquer mudanca conta como "andou".
    moved = position > m.lastProgressPos + 0.5
    if isLivePlayback() and abs(position - m.lastProgressPos) > 0.5 then moved = true
    if moved then
        m.lastProgressPos = position
        m.lastGoodPos = position
        m.lastProgressAt = now
        m.stallArmed = true
        if m.stallAttempts > 0 then
            telEvent("recovered", telSince(m.telStallSince), m.stallAttempts, "stall")
            m.stallAttempts = 0
        end if
        m.telStallSince = -1
        return
    end if
    ' So arma depois que o video comecou a andar (Android 2.17.25): um servidor
    ' lento na abertura nao e reiniciado em ciclo. Limites 20 s ao vivo / 30 s VOD.
    if m.stallArmed <> true then
        m.lastProgressAt = now
        return
    end if
    limit = 30
    if isLivePlayback() then limit = 20
    if now - m.lastProgressAt < limit then return
    if m.stallAttempts >= 3 then
        showStallError()
        return
    end if
    m.stallAttempts = m.stallAttempts + 1
    if m.telStallSince < 0 then m.telStallSince = m.telClock.TotalMilliseconds() - (now - m.lastProgressAt) * 1000
    telEvent("stall", (now - m.lastProgressAt) * 1000, m.stallAttempts, "")
    m.lastProgressAt = now
    m.hint.text = "O sinal parou de chegar. Reconectando…"
    showOsd()
    reopenCurrentContent()
end sub

sub showStallError()
    m.stallTimer.control = "stop"
    m.openTimer.control = "stop"
    m.retryTimer.control = "stop"
    persistProgress(false)
    m.video.control = "stop"
    showPlayerError("O sinal não voltou", "Não foi possível retomar depois de 3 tentativas. Confira a internet e toque em Tentar.", true)
end sub

' ---------- Abertura que nao comeca (Samsung/LG 1.1.6 e 1.1.8) ----------
' Quando o servidor segura a conexao (limite de conexoes, canal fora do ar), a
' TV fica em "Carregando" sem disparar erro. Sem comecar a tocar em 12 s (ao
' vivo; 6 s na primeira tentativa sem formato lembrado) ou 30 s (filme/episodio),
' conta como falha: 1o troca TS <-> HLS, depois reabre ate 2 vezes e mostra o erro.
' Depois que o video ja andou, quem cuida e a retomada automatica (stallArmed).
sub armOpenTimeout()
    if m.openTimer = invalid then return
    m.openTimer.control = "stop"
    limit = 30
    if isLivePlayback() then
        limit = 12
        if m.formatFallbackTried <> true and m.openAttempts = 0 and liveFormatPreference() = "auto" and rememberedLiveFormat() = "" then limit = 6
    end if
    m.openTimer.duration = limit
    m.openTimer.control = "start"
end sub

sub onOpenTimeout()
    if m.top.visible <> true or m.currentContent = invalid or m.errorPanel.visible then return
    if m.stallArmed = true then return
    state = m.video.state
    ' Pausado pelo usuario durante a abertura: espera de novo.
    if state = "paused" then
        armOpenTimeout()
        return
    end if
    if state <> "buffering" and state <> "none" then return
    print "ELVANOQ open timeout state="; state; " attempts="; m.openAttempts
    telFailed("timeout", m.openAttempts)
    if m.catchupIndex >= 0 then
        if tryNextCatchupUrl() then return
        m.stallTimer.control = "stop"
        m.video.control = "stop"
        showPlayerError("Rever indisponível", "Este programa não está disponível para rever.", false)
        return
    end if
    if tryAlternateFormat() then return
    if m.openAttempts >= 2 then
        showOpenError()
        return
    end if
    m.openAttempts = m.openAttempts + 1
    if isLivePlayback() then
        m.hint.text = "O canal não respondeu. Tentando de novo… (" + safeTrim(str(m.openAttempts)) + "/2)"
    else
        m.hint.text = "O vídeo não respondeu. Tentando de novo… (" + safeTrim(str(m.openAttempts)) + "/2)"
    end if
    showOsd()
    reopenCurrentContent()
end sub

sub showOpenError()
    if isLivePlayback() and m.catchupIndex < 0 and trySourceFallback() then return
    m.stallTimer.control = "stop"
    m.retryTimer.control = "stop"
    m.openTimer.control = "stop"
    m.video.control = "stop"
    if isLivePlayback() then
        showPlayerError("O canal não abriu", "O servidor não respondeu. O canal pode estar fora do ar ou a lista no limite de conexões. Toque em Tentar ou escolha outro canal.", true)
    else
        showPlayerError("O vídeo não abriu", "O servidor não respondeu. Confira a internet e toque em Tentar.", true)
    end if
end sub

sub reopenCurrentContent()
    if m.currentContent = invalid then return
    ' Filme/episodio: volta ao ultimo ponto que avancou de fato.
    if not isLivePlayback() and m.lastGoodPos > 0 then m.currentContent.PlayStart = m.lastGoodPos
    m.lastProgressPos = -1
    m.telReopening = true
    m.telLoadAt = m.telClock.TotalMilliseconds()
    m.video.control = "stop"
    m.video.content = m.currentContent
    m.video.control = "play"
    armOpenTimeout()
end sub

sub retryAfterStall()
    hidePlayerError()
    m.stallAttempts = 0
    m.openAttempts = 0
    m.liveRetries = 0
    m.lastProgressAt = m.stallClock.TotalSeconds()
    m.hint.text = "Reconectando…"
    showOsd()
    reopenCurrentContent()
    m.stallTimer.control = "start"
end sub

sub showPlayerError(title as String, message as String, canRetry as Boolean)
    hideOpeningCover()
    telEvent("fatal", 0, m.liveRetries + m.openAttempts + m.stallAttempts, title + ": " + message)
    m.errorRetryAllowed = canRetry
    m.top.findNode("errorTitle").text = title
    m.top.findNode("errorMessage").text = message
    if canRetry then
        m.top.findNode("errorButtonLabel").text = "OK   •   Tentar"
    else
        m.top.findNode("errorButtonLabel").text = "OK   •   Voltar"
    end if
    m.errorPanel.visible = true
end sub

sub hidePlayerError()
    m.errorPanel.visible = false
end sub

' ---------- Rever programas (catch-up) ----------

function tryNextCatchupUrl() as Boolean
    urls = m.catchupList
    if urls = invalid or m.catchupIndex < 0 then return false
    nextIndex = m.catchupIndex + 1
    if nextIndex >= urls.count() then return false
    m.catchupIndex = nextIndex
    content = CreateObject("roSGNode", "ContentNode")
    ElvDns_ApplyToContent(content, urls[nextIndex])
    content.title = m.top.contentTitle
    format = streamFormatForUrl(urls[nextIndex])
    if format <> "" then content.streamFormat = format
    m.currentContent = content
    m.hint.text = "Tentando outro formato para rever…"
    showOsd()
    m.video.control = "stop"
    m.video.content = content
    m.video.control = "play"
    resetStallWatch()
    m.stallTimer.control = "start"
    armOpenTimeout()
    return true
end function

' ---------- Diagnostico anonimo de reproducao (LG/Samsung/Whale 1.2.x) ----------
' Travamentos, falhas de abertura, trocas de formato/fonte, carregamentos de 2 s
' ou mais no meio do video, recuperacoes e telas de erro vao em lote (no maximo
' 1 envio por minuto, ate 25 eventos, 30 por conteudo) para o Portal. So o host
' do servidor (sem usuario, senha nem caminho), canal, formato e o codigo da TV
' (em hash no servidor). Apagado depois de 7 dias. Falha em silencio.

sub telInit()
    m.telClock = CreateObject("roTimespan")
    m.telQueue = []
    m.telLastSent = -60000
    m.telTimer = m.top.findNode("telTimer")
    m.telTimer.observeField("fire", "onTelTimer")
    m.telVersion = CreateObject("roAppInfo").GetValue("version_name")
    m.telHostRegex = CreateObject("roRegex", "^[a-z]+://(?:[^/?#@]*@)?([^/?#]+)", "i")
    telStartSession()
end sub

sub telStartSession()
    m.telSession = { count: 0, buffering: 0 }
    m.telWaitAt = -1
    m.telFailSince = -1
    m.telStallSince = -1
    m.telReopening = false
    if m.telClock <> invalid then m.telLoadAt = m.telClock.TotalMilliseconds() else m.telLoadAt = 0
end sub

function telSince(mark as Dynamic) as Integer
    if mark = invalid or mark < 0 then return 0
    return m.telClock.TotalMilliseconds() - mark
end function

function telHost(url as String) as String
    match = m.telHostRegex.Match(url)
    if match.count() < 2 then return ""
    return lcase(match[1])
end function

function telFormat(url as String) as String
    format = streamFormatForUrl(url)
    if format = "hls" or format = "mp4" or format = "mkv" then return format
    path = lcase(url)
    queryAt = instr(1, path, "?")
    if queryAt > 0 then path = left(path, queryAt - 1)
    if right(path, 3) = ".ts" or instr(1, path, "/live/") > 0 or instr(1, path, "/timeshift/") > 0 then return "ts"
    if format <> "" then return "other"
    return ""
end function

function telContentType() as String
    if m.catchupIndex <> invalid and m.catchupIndex >= 0 then return "catchup"
    if isLivePlayback() then return "live"
    episode = m.top.nextEpisode
    if episode <> invalid and episode.url <> invalid and episode.url <> "" then return "episode"
    if instr(1, lcase(safeTrim(m.top.contentId)), "episode") > 0 then return "episode"
    return "movie"
end function

sub telEvent(event as String, durationMs as Dynamic, attempt as Dynamic, detail as String)
    if m.telSession = invalid then return
    if m.telSession.count >= 30 then return
    if event = "buffering" then
        if m.telSession.buffering >= 10 then return
        m.telSession.buffering = m.telSession.buffering + 1
    end if
    m.telSession.count = m.telSession.count + 1
    if m.telQueue.count() >= 25 then return
    url = ""
    if m.currentContent <> invalid and m.currentContent.url <> invalid then url = m.currentContent.url
    if durationMs = invalid or durationMs < 0 then durationMs = 0
    if attempt = invalid or attempt < 0 then attempt = 0
    m.telQueue.push({ event: event, server_host: telHost(url), channel_id: safeTrim(m.top.contentId), channel_name: safeTrim(m.top.contentTitle), content_type: telContentType(), stream_format: telFormat(url), duration_ms: int(durationMs), attempt: int(attempt), detail: detail })
    telSchedule()
end sub

sub telSchedule()
    if m.telQueue.count() = 0 or m.telTimer.control = "start" then return
    waitMs = m.telLastSent + 60000 - m.telClock.TotalMilliseconds()
    if m.telQueue.count() < 10 and waitMs < 15000 then waitMs = 15000
    if waitMs < 1000 then waitMs = 1000
    m.telTimer.duration = waitMs / 1000
    m.telTimer.control = "start"
end sub

sub onTelTimer()
    m.telTimer.control = "stop"
    if m.telQueue.count() = 0 then return
    events = []
    while m.telQueue.count() > 0 and events.count() < 25
        events.push(m.telQueue.shift())
    end while
    m.telLastSent = m.telClock.TotalMilliseconds()
    task = CreateObject("roSGNode", "TelemetryService")
    task.payload = FormatJson({ action: "report", platform: "roku", app_version: m.telVersion, device_code: m.top.deviceCode, events: events })
    task.control = "RUN"
    m.telTask = task
    telSchedule()
end sub

' Falha na abertura ou no meio do video (erro do Video ou abertura sem resposta).
sub telFailed(reason as String, attempt as Dynamic)
    now = m.telClock.TotalMilliseconds()
    if m.telFailSince < 0 then m.telFailSince = m.telLoadAt
    if m.hasPlayed = true then reason = reason + " depois de tocar"
    telEvent("open_fail", now - m.telLoadAt, attempt, reason)
end sub

sub telOnVideoState(state as String)
    if state = "error" then
        telFailed("erro " + safeTrim(str(m.video.errorCode)), m.liveRetries)
    else if state = "buffering" then
        ' So conta o carregamento no meio do video (nao a abertura nem a reconexao).
        if m.hasPlayed = true and m.telReopening <> true and m.telWaitAt < 0 then m.telWaitAt = m.telClock.TotalMilliseconds()
    end if
end sub

sub telOnPlaying()
    now = m.telClock.TotalMilliseconds()
    if m.telWaitAt >= 0 then
        if now - m.telWaitAt >= 2000 then telEvent("buffering", now - m.telWaitAt, 0, "")
        m.telWaitAt = -1
    end if
    if m.telFailSince >= 0 and (m.liveRetries > 0 or m.openAttempts > 0 or m.formatFallbackTried = true) then telEvent("recovered", now - m.telFailSince, m.liveRetries + m.openAttempts, "open")
    m.telFailSince = -1
    m.telReopening = false
end sub
