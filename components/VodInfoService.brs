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

' Xtream providers return seconds or an HH:MM:SS duration string.
function vodDurationSeconds(info as Object) as Integer
    seconds = Int(val(safeTrim(info.duration_secs)))
    if seconds > 0 then return seconds
    duration = safeTrim(info.duration)
    parts = duration.Split(":")
    if parts.count() = 2 or parts.count() = 3 then
        total = 0
        for each part in parts
            if not CreateObject("roRegex", "^[0-9]+$", "").IsMatch(part) then return 0
            total = total * 60 + part.ToInt()
        end for
        return total
    end if
    minutes = val(safeTrim(info.duration_minutes))
    if minutes <= 0 then minutes = val(safeTrim(info.runtime))
    if minutes > 0 then return Int(minutes * 60)
    return 0
end function
