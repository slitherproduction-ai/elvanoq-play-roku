' Imagem larga (backdrop) e sinopse de um filme Xtream, para o destaque do Inicio.
sub init()
    m.top.functionName = "runTask"
end sub

sub runTask()
    result = {}
    result.itemId = m.top.itemId
    result.backdrop = ""
    result.plot = ""
    result.director = ""
    result.cast = ""
    result.genre = ""
    result.year = ""
    result.durationSecs = 0
    url = m.top.streamUrl
    movieAt = instr(1, url, "/movie/")
    if movieAt = 0 then
        m.top.result = result
        return
    end if
    host = left(url, movieAt - 1)
    parts = mid(url, movieAt + 7).Split("/")
    if parts.count() < 3 then
        m.top.result = result
        return
    end if
    vodId = parts[2]
    dotAt = instr(1, vodId, ".")
    if dotAt > 0 then vodId = left(vodId, dotAt - 1)

    transfer = CreateObject("roUrlTransfer")
    port = CreateObject("roMessagePort")
    transfer.SetCertificatesFile("common:/certs/ca-bundle.crt")
    transfer.SetMinimumTransferRate(1, 15)
    ElvDns_SetUrl(transfer, host + "/player_api.php?username=" + parts[0] + "&password=" + parts[1] + "&action=get_vod_info&vod_id=" + vodId)
    transfer.SetPort(port)
    transfer.EnableEncodings(true)
    if transfer.AsyncGetToString() = true then
        event = wait(15000, port)
        if type(event) = "roUrlEvent" and event.GetResponseCode() = 200 then
            json = ParseJson(event.GetString())
            if json <> invalid and type(json) = "roAssociativeArray" and json.info <> invalid and type(json.info) = "roAssociativeArray" then
                info = json.info
                result.backdrop = firstImage(info.backdrop_path)
                result.plot = safeTrim(info.plot)
                if result.plot = "" then result.plot = safeTrim(info.description)
                ' Detalhes do canvas: direcao, elenco, genero, ano e duracao.
                result.director = safeTrim(info.director)
                result.cast = safeTrim(info.cast)
                if result.cast = "" then result.cast = safeTrim(info.actors)
                result.genre = safeTrim(info.genre)
                year = safeTrim(info.releasedate)
                if year = "" then year = safeTrim(info.release_date)
                if len(year) >= 4 then result.year = left(year, 4)
                result.durationSecs = vodDurationSeconds(info)
                ' Alguns paineis mandam a duracao so em movie_data (Android 2.17.88).
                if result.durationSecs = 0 and json.movie_data <> invalid and type(json.movie_data) = "roAssociativeArray" then result.durationSecs = vodDurationSeconds(json.movie_data)
            end if
        else
            transfer.AsyncCancel()
        end if
    end if
    m.top.result = result
end sub

' backdrop_path pode vir como lista ou como texto.
function firstImage(value)
    if value = invalid then return ""
    if type(value) = "roArray" then
        for each entry in value
            candidate = safeTrim(entry)
            if left(lcase(candidate), 4) = "http" then return candidate
        end for
        return ""
    end if
    candidate = safeTrim(value)
    if left(lcase(candidate), 4) = "http" then return candidate
    return ""
end function

' Duracao do painel, igual ao Android 2.17.88 (features/details/duration.ts):
' duration_secs; ou "01:45:00", "01:45" (horas:minutos), "105", "105 min",
' "1h 45min"; ou duration_minutes / runtime.
function vodDurationSeconds(info as Object) as Integer
    seconds = Int(val(safeTrim(info.duration_secs)))
    if seconds > 0 then return seconds
    duration = lcase(safeTrim(info.duration))
    clock = CreateObject("roRegex", "^([0-9]+):([0-5][0-9])(:([0-5][0-9]))?$", "")
    found = clock.Match(duration)
    if found.count() > 2 then return (found[1].ToInt() * 60 + found[2].ToInt()) * 60
    hours = CreateObject("roRegex", "^([0-9]+)\s*h(\s*([0-9]+)\s*(min)?)?$", "")
    found = hours.Match(duration)
    if found.count() > 1 then
        mins = 0
        if found.count() > 3 and found[3] <> "" then mins = found[3].ToInt()
        return (found[1].ToInt() * 60 + mins) * 60
    end if
    plain = CreateObject("roRegex", "^([0-9]+)\s*(min|minutos|minuto)?$", "")
    found = plain.Match(duration)
    if found.count() > 1 and found[1].ToInt() > 0 then return found[1].ToInt() * 60
    minutes = val(safeTrim(info.duration_minutes))
    if minutes <= 0 then minutes = val(safeTrim(info.runtime))
    if minutes > 0 then return Int(minutes * 60)
    return 0
end function
