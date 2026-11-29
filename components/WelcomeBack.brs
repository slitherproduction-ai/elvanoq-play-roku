' "Bem-vindo de volta": comandos "start" / "finish" / "hide" pelo campo command;
' etapas pelo campo stage (0 licenca, 1 servidor, 2 catalogo, 3 pronto; so avanca).

sub init()
    i18nAttach(m.top)
    m.progress = m.top.findNode("progress")
    m.greeting = m.top.findNode("greeting")
    m.title = m.top.findNode("title")
    m.status = m.top.findNode("status")
    m.countsLabel = m.top.findNode("countsLabel")
    m.tip = m.top.findNode("tip")
    m.tipsGroup = m.top.findNode("tips")
    m.comet = m.top.findNode("comet")
    m.card = m.top.findNode("card")
    m.cardTitle = m.top.findNode("cardTitle")
    m.cardFill = m.top.findNode("cardFill")
    m.root = m.top.findNode("welcomeRoot")
    m.ring = m.top.findNode("ring")
    ' Medidas do canvas x 1,45.
    m.greeting.font = appFont(20, "regular")
    m.greeting.color = "0x8C97A8FF"
    m.title.font = appFont(38, "bold")
    m.title.color = "0xEEF2F8FF"
    m.status.font = appFont(20, "regular")
    m.status.color = "0xB8C1CEFF"
    m.countsLabel.font = appFont(20, "regular")
    m.countsLabel.color = "0xB8C1CEFF"
    lead = m.top.findNode("tipLead")
    lead.font = appFont(20, "regular")
    lead.color = "0x8C97A8FF"
    m.tip.font = appFont(22, "regular")
    m.tip.color = "0xB8C1CEFF"
    cardLabel = m.top.findNode("cardLabel")
    cardLabel.font = appFont(20, "regular")
    cardLabel.color = "0x8C97A8FF"
    m.cardTitle.font = appFont(22, "semibold")
    m.cardTitle.color = "0xEEF2F8FF"
    m.labels = ["Conferindo a licença", "Conectando ao servidor", "Carregando o catálogo", "Tudo pronto"]
    m.fills = [8, 16, 23, 25]
    m.tips = ["No ao vivo, aperte → duas vezes para abrir as opções do canal.", "Segure OK num canal ou filme para salvar na Minha Lista.", "Em Ajustes você esconde as categorias que não usa."]
    m.frame = 0
    m.target = 0
    m.progressTimer = m.top.findNode("progressTimer")
    m.progressTimer.observeField("fire", "onProgressTick")
    m.tipTimer = m.top.findNode("tipTimer")
    m.tipTimer.observeField("fire", "nextTip")
    m.readyTimer = m.top.findNode("readyTimer")
    m.readyTimer.observeField("fire", "onReady")
    m.guardTimer = m.top.findNode("guardTimer")
    m.guardTimer.observeField("fire", "onGuard")
    m.outAnim = m.top.findNode("outAnim")
    m.outAnim.observeField("state", "onOutState")
end sub

sub onCommand()
    command = m.top.command
    if command = "start" then
        startWelcome()
    else if command = "finish" then
        finishWelcome()
    else if command = "hide" then
        hideWelcome()
    end if
end sub

function welcomeGreeting() as String
    now = CreateObject("roDateTime")
    now.ToLocalTime()
    hour = now.GetHours()
    if hour >= 5 and hour < 12 then return "Bom dia"
    if hour >= 12 and hour < 18 then return "Boa tarde"
    return "Boa noite"
end function

sub startWelcome()
    name = safeTrim(m.top.listName)
    if name = "" then name = "Minha lista"
    m.greeting.text = i18nTr(welcomeGreeting()) + " · " + name
    m.countsLabel.text = ""
    m.countsLabel.visible = false
    m.status.visible = true
    m.card.visible = false
    m.comet.visible = true
    m.tipsGroup.visible = true
    m.frame = 0
    m.target = 0
    m.progress.uri = "pkg:/images/welcome/progress_00.png"
    m.root.opacity = 1
    m.ring.scale = [1.0, 1.0]
    m.top.active = true
    m.top.visible = true
    m.top.stage = -1
    m.top.stage = 0
    m.top.findNode("cometAnim").control = "start"
    m.top.findNode("introAnim").control = "start"
    ' Comeca pela dica ainda nao vista nesta TV.
    section = CreateObject("roRegistrySection", "ELVANOQPlay")
    seen = section.Read("welcome_tip")
    m.tipIndex = -1
    if seen <> "" then m.tipIndex = (seen.ToInt() - 1) mod m.tips.count()
    section.Write("welcome_tip", ((m.tipIndex + 2) mod m.tips.count()).ToStr())
    section.Flush()
    nextTip()
    m.tipTimer.control = "start"
    m.guardTimer.control = "start"
end sub

sub onStage()
    stage = m.top.stage
    if stage < 0 or stage > 3 then return
    m.target = m.fills[stage]
    m.progressTimer.control = "start"
    renderStatus()
end sub

' "Etapa · NN%": o percentual acompanha o anel.
sub renderStatus()
    stage = m.top.stage
    if stage < 0 or stage > 2 then return
    m.status.text = i18nTr(m.labels[stage]) + " · " + Int(m.frame * 100 / 25).ToStr() + "%"
end sub

sub onProgressTick()
    if m.frame = m.target then
        m.progressTimer.control = "stop"
        return
    end if
    if m.frame < m.target then m.frame = m.frame + 1 else m.frame = m.target
    index = m.frame.ToStr()
    if len(index) < 2 then index = "0" + index
    m.progress.uri = "pkg:/images/welcome/progress_" + index + ".png"
    renderStatus()
end sub

sub nextTip()
    m.tipIndex = (m.tipIndex + 1) mod m.tips.count()
    m.tip.text = i18nTr(m.tips[m.tipIndex])
    ' Pontos: o atual mais largo (23), os outros 7, espaco de 9.
    total = 23 + 7 * (m.tips.count() - 1) + 9 * (m.tips.count() - 1)
    x = Int((1920 - total) / 2)
    for i = 0 to 2
        dot = m.top.findNode("dot" + i.ToStr())
        if i = m.tipIndex then
            dot.width = 23
            dot.color = "0xEEF2F8FF"
        else
            dot.width = 7
            dot.color = "0xEEF2F840"
        end if
        dot.translation = [x, 976]
        x = x + dot.width + 9
    end for
    anim = m.top.findNode("tipAnim")
    anim.control = "stop"
    anim.control = "start"
end sub

' Ultimo filme ou episodio em andamento (so titulo e progresso; nada de URL).
function welcomeResumeItem() as Dynamic
    state = loadLocalState()
    for each item in state.continue_watching
        progress = item.progress_seconds
        duration = item.duration_seconds
        if item.completed <> true and progress <> invalid and duration <> invalid then
            if progress > 0 and duration > 0 then return item
        end if
    end for
    return invalid
end function

' Catalogo pronto: totais, "Continuar de onde parou" e saida em iris (finished ao fim).
sub finishWelcome()
    if m.top.active <> true then
        m.top.finished = true
        return
    end if
    if m.top.stage < 3 then m.top.stage = 3
    m.status.visible = false
    m.comet.visible = false
    m.tipsGroup.visible = false
    m.tipTimer.control = "stop"
    m.countsLabel.text = m.top.counts
    m.countsLabel.visible = true
    item = welcomeResumeItem()
    if item <> invalid then
        title = ""
        if item.title <> invalid then title = item.title
        remaining = Int((item.duration_seconds - item.progress_seconds) / 60)
        if remaining < 1 then remaining = 1
        m.cardTitle.text = title + " · " + remaining.ToStr() + " min"
        fill = Int(217 * item.progress_seconds / item.duration_seconds)
        if fill < 1 then fill = 1
        if fill > 217 then fill = 217
        m.cardFill.width = fill
        m.card.visible = true
    end if
    m.guardTimer.control = "stop"
    m.readyTimer.control = "start"
end sub

sub onReady()
    m.outAnim.control = "start"
end sub

sub onOutState()
    if m.outAnim.state <> "stopped" then return
    stopAll()
    m.top.finished = true
end sub

sub hideWelcome()
    stopAll()
end sub

sub onGuard()
    if m.top.active = true then m.top.timedOut = true
end sub

sub stopAll()
    m.top.active = false
    m.top.visible = false
    for each id in ["cometAnim", "introAnim", "tipAnim", "outAnim"]
        anim = m.top.findNode(id)
        if id <> "outAnim" then anim.control = "stop"
    end for
    m.progressTimer.control = "stop"
    m.tipTimer.control = "stop"
    m.readyTimer.control = "stop"
    m.guardTimer.control = "stop"
end sub
