# Changelog — ELVANOQ Play Roku

## 1.1.23 (build 23)

### Correção — tela preta ao abrir pela prévia (teste físico 05/12)

- Na TV, OK com a prévia tocando deixava a tela toda preta (o canal não aparecia) e o Voltar também ficava preto: a Roku não redesenha o `Video` quando ele muda de tamanho **tocando**. Agora o vídeo da prévia **para antes** de voltar ao tamanho da tela e abre o canal em tela cheia em seguida (no mesmo `Video`, um decodificador só). Lista sem 2 conexões livres: espera 1,2 s o servidor soltar a conexão da prévia ("Abrindo canal…"). O Voltar não encolhe mais o vídeo tocando: fecha o player e a TV ao Vivo abre a prévia de novo no canal.
- O primeiro Voltar continua fechando os controles quando eles estão na tela (como no Android); com a tela limpa, um Voltar sai do canal.

### Revisão de desempenho (mesma versão)

- **Canal abre mais rápido**: a fila de canais (milhares em "Todas") era copiada 3 a 4 vezes a cada OK antes de o canal começar a abrir. Agora a TV ao Vivo manda só a versão da lista (`queueKey`) e a fila (`channelQueue`) só vai de novo ao player quando a lista visível muda.
- **Prebuffer**: ao sair do canal bufferizado a conexão é solta na hora (listas de 1 tela recusavam o canal seguinte); trocar de categoria também cancela. Prebuffer com mais de 25 s não é reaproveitado (o ao vivo ficaria atrasado ou viria erro + reconexão).
- **Troca de canal por ▲/▼ sem abrir cada toque**: os toques se acumulam e só o canal final abre (0,4 s depois do último). O OSD já mostra número e nome do canal escolhido.
- **1ª reconexão em 1,5 s** quando o canal ainda não abriu (antes 3 s).
- **Prévia e tela cheia no mesmo vídeo**: a prévia da TV ao Vivo agora toca no `Video` do player, posicionado no quadro da prévia (selo "Ao vivo" desenhado pelo player). No OK do mesmo canal o vídeo só cresce para a tela cheia — sem fechar a conexão, sem a espera de 1,2 s das listas de 1 tela e sem novo carregamento. No Voltar do ao vivo o vídeo encolhe de volta para a prévia e continua tocando. A prévia também aproveita o prebuffer do canal (mesma conexão). Só um vídeo decodificando por vez. Fora da TV ao Vivo, rever programa ou erro: o player para como antes.
- **Prévia automática (igual ao Android)**: com o foco parado ~0,8 s num canal, a prévia começa sozinha, sem apertar → (→ continua abrindo na hora). Ela substitui o prebuffer escondido: é o mesmo vídeo, então no OK só cresce. Ao mudar de canal a prévia anterior é solta na hora; OK logo depois de mudar, em lista de 1 tela, espera só o que falta dos 1,2 s. A dica da TV ao Vivo passa a ser "OK tela cheia · * favorito".
- **Tecla * em destaque**: embaixo da prévia, as teclas aparecem como botões — `[OK] Tela cheia` e `[*] ♡ Favoritar este canal` (ou "Tirar dos favoritos", com o coração vermelho). Depois do *, o texto confirma por 2 s ("Adicionado aos favoritos" / "Removido dos favoritos"). No player ao vivo, ao lado de "Trocar de canal", o mesmo botão `[*] ♡ Favoritar`; o * do player agora vale para todas as qualidades do canal agrupado (como na lista) e a lista volta com os corações atualizados.
- **Prévia com DNS seguro**: a prévia abre pelo IP como o player (o player monta o conteúdo, com o formato lembrado).
- **Guia**: programas que já acabaram saem do "Agora" e do player (o "a seguir" vira o atual; barra e restante pela hora do servidor); com pouco guia sobrando, busca de novo. Guia que falhou tenta de novo depois de 2 min (antes ficava "sem programação" até reabrir o app). Cada pedido de guia guarda sua referência até o resultado (antes só o último; o de um canal anterior podia nunca chegar).
- **TV ao Vivo mais leve (listas M3U)**: favoritos num índice (antes canais × favoritos comparações), canais indexados por categoria (trocar de categoria não percorre a lista inteira) e a lista não é recopiada para a seção a cada entrada — a TV ao Vivo volta na mesma categoria e canal, como nas listas Xtream.
- **Listas Xtream**: as três listas de categorias são baixadas ao mesmo tempo na abertura; a primeira categoria da TV ao Vivo é pré-carregada (sem favoritos), e pedidos repetidos da mesma categoria não abrem um segundo download.
- Sobre: entradas da 1.1.22 e 1.1.23 no histórico do app (faltavam).

- **Lista vencida:** quando o servidor não devolve o JSON do Xtream (corpo vazio, "null", texto como "Account expired" ou avisos do PHP antes do JSON), o canal não mostra mais "A resposta não é uma lista". Lê o JSON mesmo com lixo em volta, reconhece o texto de conta vencida/bloqueada e testa o servidor com um usuário falso (`xtreamServerAnswers`): se ele responder como Xtream, mostra **"A lista venceu ou foi bloqueada"**. Endereço errado continua "A resposta não é uma lista".

## 1.1.22 (build 22)

- **Igual ao Android 2.17.88/2.17.89:** TV ao Vivo, Filmes e Séries com o mesmo fundo do catálogo (azul no canto superior esquerdo, `images/canvas/catalog_bg.jpg`, o mesmo degradê das TVs web); as máscaras dos cantos dos pôsteres acompanham a cor do fundo.
- **Identidade EP** (as mesmas imagens do Samsung MSX / LG MSX): ícones do canal, splash novo (imagem de 02/12/2026), logos e o símbolo do Bem-vindo de volta.
- **Canal abre quase na hora (prebuffer)**: com o foco parado ~0,8 s num canal da TV ao Vivo (prévia desligada), o player de tela cheia já conecta e bufferiza aquele canal (`control = "prebuffer"`); no OK só dá play, como a prévia emprestada do Android. Um canal por vez; erro no prebuffer só descarta o buffer; → (prévia) e sair da TV ao Vivo cancelam (lista sem 2 conexões livres espera 1,2 s antes da prévia).
- **Canal abre mais rápido**: o player guarda uma cópia local da fila de canais em vez de ler o campo `liveQueue` a cada uso (cada leitura copiava a lista inteira — milhares de canais em "Todas" — várias vezes por abertura e a cada atualização de posição). A troca de canal por ▲/▼ também não copia mais a lista para fora e de volta.
- **Da prévia para a tela cheia sem espera** quando a lista tem 2 ou mais conexões livres (`max_connections − active_cons` da conta Xtream, guardado ao carregar o catálogo). Listas de 1 tela, ou com a outra tela em uso, continuam com a espera de 1,2 s.
- **Favoritos com troca de qualidade**: favoritar um canal agrupado (FHD/HD/SD…) salva todas as qualidades, não só a primeira; nos Favoritos o canal continua agrupado e o player mostra a troca. Favoritos antigos, salvos só com o FHD, recebem as outras qualidades do mesmo canal quando "Juntar qualidades" está ligado (listas carregadas por categoria só a partir do próximo favorito).
- Duração dos filmes também lida de `movie_data` e com os mesmos formatos do Android: "01:45:00", "01:45" (horas:minutos), "105", "105 min" e "1h 45min".


## 1.1.21 (build 21)

- Smart Connection em Ajustes, com ícone de rede, seleção direta de Automático/Google/Cloudflare/Desligado e restauração do padrão.
- Trocar o modo limpa os IPs DNS antigos; preserva login, licença e listas.
- Duração dos filmes aceita duration_secs, HH:MM:SS, MM:SS, duration_minutes e runtime.
- Ao fechar detalhes, restaura o indicador de foco do catálogo sem reconstruir a grade.
- Mantidos o painel de qualidades existente e o fallback DNS limitado a HTTP após falha de resolução.


## 1.1.20 (build 20)

- **DNS seguro com os 4 modos** (igual às TVs web e ao Android): Automático (Google → Cloudflare → Portal), Google, Cloudflare ou Desligado; em Ajustes › Reprodução, OK passa pelos modos e os botões mostram o escolhido.
- **Telas iguais ao canvas do redesign autoral**: Início com destaque de 800 px, menu com ícone + texto (Início sublinhado, Ajustes com texto), Assistir/Minha Lista no tamanho do texto, Continuar assistindo primeiro (cartões 362×203 com barra, título e "N min restantes") e Novidades abaixo; TV ao Vivo em três colunas com divisórias, totais por categoria, logo ou iniciais, número, coração (cheio/contorno), prévia 783×440 com selo Ao vivo, "número · categoria", horários com barra e guia com AGORA; Player com um degradê só, "Voltar"/"Voltar · Lista de canais", relógio, "● Ao vivo  101 · Categoria", programa atual e "A seguir", tempos (início · N min restantes · fim; filme: "Termina às · −m:ss"), botões redondos play/−10/+10 com ícones e Áudio/Legendas/Fonte à direita; Detalhes com fundo inteiro, meta "ano · gênero · duração · ★ nota", Termina às/Direção/Elenco (get_vod_info), "Continuar · restam N min" com barra, Recomendados para você, temporadas sublinhadas e episódios 362×203 com "✓ Assistido"/"Restam N min"; Ajustes com menu à esquerda (Listas, Reprodução, Controle parental, Categorias visíveis, Idioma, Sobre o aplicativo), Reprodução com chave e DNS em botões, e Sobre em página própria (versão, O que mudou, versões anteriores e ficha).
- **Redesign autoral** (igual a Android, LG, Samsung, MSX, Whale e Vega): paleta autoral (#080B11, azul #7FB2FF), rótulos em frase (sem caixa alta), foco sutil (fundo translúcido + borda clara, sem pílula branca) e anel fino nos pôsteres. Ativação: mesma tela, só cores.
- **Player ao vivo**: sem −10s, Pausar e +10s; no lugar, a dica "▲▼ Trocar de canal" (as teclas continuam iguais). Áudio, Legendas e Fonte mantidos; rever programa mantém todos os controles.
- **Ajustes › DNS seguro**: OK liga ou desliga (registro `ElvDns`/`mode`, o mesmo do `ElvDns.brs`).
- **Bem-vindo de volta**: anel fino com um só cometa (sem halo, órbita e satélite; imagens regeradas), símbolo parado, título menor (64), saudação apagada, chip só com contorno, dicas a cada 3 s e saída em íris (esmaece ampliando).

## 1.1.19 (build 19)

- **Lista de qualidades no player ao vivo** (design aprovado no canvas; igual a LG/Samsung/MSX/Whale): OK no botão Fonte deixa de alternar em ciclo e abre um painel acima dele com as qualidades do canal (FHD, HD, SD…), a atual marcada. Cima/Baixo escolhe, OK troca, Voltar fecha; até 7 linhas, a janela acompanha o foco. Depois da troca o foco continua em Fonte.
- Simulador de pré-envio acompanhando a versão (estava em 1.1.17).

## 1.1.18 (build 18)

- **DNS seguro** (igual a Android 2.17.83, LG 1.2.5, Samsung 1.2.6, MSX 1.2.12, Whale 1.0.6 e Vega 1.2.4; especificação `claude/dns-alternativo.md` do Projeto). Novo `source/ElvDns.brs`: quando um pedido Xtream falha com `-6` (o DNS da internet não achou o servidor), o `CatalogService` pergunta o IP ao Google (`https://8.8.8.8/resolve`), à Cloudflare (`https://1.1.1.1/dns-query`) e ao Portal (função `dns-resolve`), descarta `0.0.0.0`/`127.x`, guarda o IP no registro (`ElvDns`) por 6 h e repete pelo IP com o cabeçalho `Host` original. Enquanto valer, catálogo M3U/Xtream, busca, séries, filmes, guia (`SeriesService`, `VodInfoService`, `EpgService`) e o vídeo (`PlayerView`, `HttpHeaders`) vão pelo IP. Se nem pelo IP responder, a marcação é desfeita. Só `http://`. A conexão continua saindo da Roku (pedido do dono do servidor). Desligar: registro `ElvDns`, chave `mode` = `off`.
- A testar na Roku: se o `Host` trocado é respeitado pelo `roUrlTransfer` e pelo `Video` (painéis que dependem dele).
- Sobre: entrada da 1.1.18 no histórico.

## 1.1.17 (build 17)

- **Acesso por código do servidor lembrado na Roku** (mesmo das versões LG, Samsung, MSX e Whale): ao reabrir, o "Bem-vindo de volta" aparecia e voltava para a ativação, porque usuário e senha do acesso por código ficavam só em memória. Agora código, servidor, usuário e senha ficam salvos (`code_login` no registro) só depois que a lista abre; na abertura, depois do registro do aparelho, o código é conferido no Portal (`roku-server-code-resolve`) e o app entra sozinho com o Bem-vindo na tela (licença pendente do Portal não encerra o Bem-vindo nesse caso). Sem internet usa o último servidor salvo; código cancelado ou recusado apaga o acesso salvo e volta para a ativação com o motivo; "Excluir login" apaga. Conferido no simulador (Bem-vindo → Tudo pronto → Início com o controle funcionando).

## 1.1.16 (build 16)

- **Bem-vindo de volta** (design aprovado no canvas; igual a LG/Samsung/MSX/Whale; componente `WelcomeBack`): Roku licenciada com lista salva abre direto nesta tela, centralizada no fundo do login, enquanto confere a licença, conecta no servidor da lista e carrega o catálogo. Anel de progresso em volta do símbolo do ELVANOQ Play que avança com as etapas reais (26 quadros em `images/welcome/`), cometa, órbita e satélite girando com `Animation`, símbolo "respirando", saudação pela hora, nome da lista, etapa atual, totais no fim ("Tudo pronto") e dicas. Esmaece para a Início com o foco já nela. Licença negada/pendente, sem lista no Portal, falha de sincronização ou servidor IPTV recusando: some e a ativação aparece como antes (trava de 60 s). Voltar sai do app. Substitui o aviso antigo de 1,2 s. Conferido no simulador (lista do Portal, falha do servidor e foco na Início).

## 1.1.15 (build 15)

- **Controle sem resposta na tela inicial (desde a 1.1.12)**: a tela inicial passou a abrir escondida até a lista autenticar, com o foco na Scene da ativação; na Roku de verdade o foco podia não voltar para a AppShell e nenhuma tecla funcionava (confirmado no aparelho: 1.1.11 ok, 1.1.12–1.1.14 travadas; reproduzido no simulador tirando o foco da AppShell). Agora a MainScene dá o foco para a AppShell assim que a lista autentica e, se uma tecla chegar na Scene com a tela inicial aberta, devolve o foco e entrega a mesma tecla para a AppShell (`remoteKey`).

## 1.1.14 (build 14)

- **Diagnóstico anônimo de reprodução** (mesmo do LG/Samsung/Whale; `components/TelemetryService`): o player registra travamentos (`stall`), falhas de abertura (`open_fail`, por erro do Video ou abertura sem resposta), troca de formato HLS↔TS (`format_switch`), troca de fonte/qualidade (`source_switch`, incluindo TV sem H.265), carregamentos de 2 s ou mais no meio do vídeo (`buffering`), recuperação (`recovered`) e tela de erro (`fatal`). Vai em lote (no máximo 1 envio por minuto, até 25 eventos, 30 por conteúdo) para a função `tv-telemetry` do Supabase e aparece no Portal. Só o host do servidor (sem usuário, senha nem caminho), o canal, o formato e o código da TV (em hash no servidor); apagado depois de 7 dias. Falha em silêncio. Conferido no simulador: o lote sai com host `iptv.teste.com:8080`, formato `ts` e versão 1.1.14.

## 1.1.13 (build 13)

- **Cancelar o login por código retoma a lista do Portal na hora** (paridade com a LG/Samsung de 25/11, "resume portal playlist after cancelled server-code login"): cancelar em qualquer etapa (código, usuário ou senha) passa pelo mesmo `cancelServerCodeLogin`, que limpa o código e o servidor digitados, marca a lista do Portal para ser buscada de novo e consulta a licença na hora. Antes, cancelar já no código só devolvia o foco e a TV esperava a consulta automática do minuto seguinte. "Verificar ativação" também volta a buscar a lista vinculada, e a mensagem com a licença ativa passa a ser "Licença ativa. Buscando sua lista no Portal…".
- Simulador de pré-envio (`tests/roku_preflight_simulator.py`) acompanhando a versão (estava em 1.1.11).

## 1.1.11 (build 11)

- **O app fechava logo depois de entrar em listas muito grandes** (EXIT_BRIGHTSCRIPT_CRASH, visto no ELVANOQ Roku Sim com a lista `ftspl26`): as Novidades da 1.1.9 baixam a lista completa de filmes para o `cachefs:`, e numa lista maior que o espaço livre a gravação falhava com ENOSPC e encerrava o canal. Agora o download só acontece com o cache tendo pelo menos 64 MB no total e 48 MB livres (`recentCacheHasRoom`, por `roFileSystem.GetVolumeInfo`); sem espaço, as Novidades ficam com a categoria de lançamentos, como antes da 1.1.9. O arquivo passa a ser o mesmo da Busca (`searchCachePath`), para não guardar duas cópias, e os arquivos antigos `elvanoq-recentes-*` são apagados. Reproduzido e conferido no simulador com uma lista de 140 mil filmes (37 MB): antes encerrava, agora abre a Início.
- No simulador (cache de 32 MB), as Novidades usam sempre a categoria de lançamentos.

## 1.1.10 (build 10)

- **Entrar com código do servidor volta a pedir usuário e senha:** a resposta do Portal traz o servidor em `payload.server.host`, que o app não lia ("O Portal não retornou um servidor compatível"). Além disso, o código já ativa a TV no Portal, e a consulta automática de licença (a cada minuto) abria a Início vazia por cima do teclado. Agora o app lê os dois formatos de resposta, pausa a consulta durante o login por código e não descarta o código quando outra consulta está em andamento; erros do Portal aparecem com a mensagem dele.
- **Correções achadas no ELVANOQ Roku Sim:** o ZIP de sideload do workflow passa a levar a pasta `locale/` (sem ela, a versão em inglês ficava sem `pkg:/locale/en.json`); o texto de ajuda dos teclados (servidor, usuário, senha, código do servidor e buscas) volta a aparecer, porque o campo `message` do `StandardKeyboardDialog` recebe lista de textos, não texto solto.
- **Por que a lista não abre** (Android 2.17.77): sem resposta do servidor da lista, o código do `roUrlTransfer` diz se o nome não foi encontrado (-6) ou se a conexão falhou, e o DNS público do Google (HTTPS, só o nome do servidor) confirma se o endereço existe. Mensagens: bloqueio de DNS provável (com a dica de trocar o DNS do roteador), endereço que não existe, servidor que não responde ou aparelho sem internet (`xtreamConnectionProblem` no `CatalogService.brs`).
- **Interruptor Juntar qualidades** (Android 2.17.76): Ajustes › Conteúdo › Juntar qualidades, ligado por padrão (`joinQualitiesEnabled` em `source/ListPrefs.brs`). Desligado, cada canal da lista volta a ter a sua linha e o player fica sem o botão Fonte; vale a partir da próxima categoria aberta. Ajustes com 7 linhas (Sistema desce 86 px).
- **Qualidades do mesmo canal numa linha** (19/11; Android 2.17.75): na TV ao Vivo, canais da mesma categoria cujo nome, sem as marcas de qualidade (4K, FHD, HD, SD, H265, ALT, Backup, Opção N, ᴴᴰ…), é igual viram uma linha com o nome limpo e "N fontes" (`source/ChannelGroups.brs`; listas de até 3000 canais). Coração vale para o grupo. No player, o 6º botão "Fonte" (só ao vivo com mais de uma fonte) mostra "FHD 1/3" e troca de fonte; se a fonte não abre, a próxima é tentada sozinha; TV sem H.265 passa para HD/SD entre as fontes. ▲/▼ trocam de canal, não de qualidade.
- **Erros da lista com motivo:** lista vencida (com a data), bloqueada, usuário recusado, HTTP 401/403, servidor fora do ar (5xx) e resposta que não é uma lista.
- **Hora do servidor no guia** (`source/ServerClock.brs`, `m.global.clockOffset`): com o relógio do aparelho errado, o guia usa a hora do servidor (cabeçalho `Date` de duas respostas que concordam ou `timestamp_now`; só a partir de 2 min).

- **Novidades para você sem versões repetidas** (mesma regra do `dedupeTitleVariants` do Android): o agrupamento passa a ignorar marcações entre colchetes/parênteses que são só versão, qualidade ou ano (`[L]`, `[D]`, `(DUB)`, `(Legendado)`, `[Nacional]`, `(Dual)`, `(2024)`, `[4K]`…), palavras técnicas fora delas (FHD, 4K, HDR, HEVC, Dublado, Legendado, Dual…), acentos, maiúsculas e pontuação. Antes só caíam DUB/LEG/HD soltos, e "Filme [L]" e "Filme" apareciam como dois títulos. Entre as versões fica a Dublada (depois sem marca, Nacional e Legendada), na posição da mais nova. Trechos que fazem parte do nome continuam, como "Duna (Parte Dois)".

## 1.1.9 (build 9)

- **Novidades para você igual ao Android** (`recentTitles` do Android, mesma regra da LG/Samsung 1.2.1): nas listas Xtream, a fileira passa a mostrar os filmes adicionados mais recentemente no **catálogo inteiro** (data `added`), e não mais só os primeiros 150 da categoria de lançamentos. A Início abre como antes (com a última lista de Novidades guardada em `cachefs:/elvanoq-recentes.json`, ou a semente de lançamentos na primeira vez) e, em segundo plano (`CatalogService` modo `recent`), baixa a lista completa de filmes para o cache, lê em blocos de 256 KB como a Busca, separa os 60 mais novos (ordem estável) e só converte esses em itens; depois troca só a fileira (`HomeView.setRecentTitles`), sem mexer no destaque. Versões do mesmo título agrupadas; mostra 30. Séries só completam quando a lista tem menos de 60 filmes, na ordem do servidor. Categorias adultas ficam de fora. Lista M3U sem mudança.

## 1.1.8 (build 8)

Paridade com o redesign de TV do Android 2.17.61–2.17.63 (mesmo sistema visual no Android, Roku, LG e MSX).

- **Idioma do aplicativo: Português, English ou Automático** (canvas "Idioma do aplicativo", telas 9 e 10; mesmo do Android 2.17.72 e da LG/MSX). Na ativação, pílula com globo e "Português (Brasil)" a 36 px do relógio (↑ a partir do botão principal); OK abre a janela de escolha com ✓ no idioma em uso e foco em pílula clara. Também em Ajustes › Sistema › Idioma. Automático segue o idioma do Roku; a escolha fica no registry e o idioma troca na hora. `source/I18n.brs` observa os Labels dos componentes e traduz pelo dicionário `locale/en.json` (texto exato ou modelo com partes variáveis), inclusive as caixas de diálogo padrão; em português nada muda. Relógio no formato do idioma e botões da ativação medidos pelo texto em inglês. Ícones `icon_language`, `icon_chevron_down` e `icon_check`.
- **Ativação no layout do canvas** ("Proposta visual Login e Ativação", tela 3): coluna à esquerda com título 72, passos com número ciano a cada 66 px, cartão escuro com a legenda e o código numa linha só, botão claro "Entrar com código do servidor" (760×76) e atalhos menores; QR code num cartão `#0E1524` à direita (quadro branco de 300 px) e rodapé com status e versão.
- **Ajustes no padrão da LG/MSX 1.2.0:** fundo `#070B14` com brilho azul no topo, título "Ajustes" e "Conteúdo e sistema desta TV", grupos CONTEÚDO (Controle parental, Categorias visíveis, Formato do ao vivo) e SISTEMA (Conta, Sobre) em linhas com ícone ciano, título, descrição, valor à direita ("0 protegidas", "Todas visíveis", "Automático", "Versão 1.1.8") e seta; foco com contorno ciano. Cartão de detalhes à direita com ícone grande, título, texto, valor em ciano e dica; em Sobre, as últimas novidades. Ícones novos `icon_lock`, `icon_grid`, `icon_broadcast`, `icon_sparkles` e `icon_chevron` (mesmos desenhos da LG/MSX).
- **Imagens sem borrar e com reserva do TMDB** (Android 2.17.68, `source/ImageChain.brs`): quando o servidor de imagens do TMDB não responde, o destaque da Início e o fundo e a capa dos Detalhes tentam o mesmo arquivo em `media.themoviedb.org`, depois a imagem da lista. A capa vertical só preenche o destaque ou o fundo dos Detalhes quando é do TMDB, pedida em 1280 px; antes, a capa pequena do servidor (ou a de 500 px nos Detalhes) era ampliada para 1920 px e ficava borrada. Sem imagem larga, o destaque mostra a capa inteira à direita, sem ampliar (como no Android), e os Detalhes ficam só com a cor e os degradês.
- **Ativação e Bem-vindo de volta** (canvas "Proposta visual Login e Ativação", mesmo fundo de hoje): passos com número ciano sobre `#1A2438`; código da TV numa linha só e menor (34 px), num cartão escuro sem borda ciano; "Entrar com código do servidor", "Verificar ativação" e "Como ativar" em superfície escura, com o foco em pílula clara e texto escuro. Na primeira abertura com lista salva, "Bem-vindo de volta" com o nome da lista e uma barra de 1,2 s por cima da Início, que já carrega por baixo — entra sozinho, sem apertar nada.
- **Ícones iguais em todas as versões:** `icon_home`, `icon_live` (TV com antena), `icon_movies`, `icon_series`, `icon_list` e `icon_settings` redesenhados a partir dos mesmos caminhos do canvas e do Android 2.17.66 (traço 2, viewBox 24).
- **Menu com ícones na Início:** os seis blocos dão lugar a um menu no topo, ao lado da marca — Início, TV ao Vivo, Filmes, Séries e Minha Lista em pílulas com ícone, Ajustes só com ícone e o relógio à direita. Sem atalho de Busca (ela continua dentro de Filmes e Séries). Aba ativa com fundo elevado `#1A2438` e ícone ciano; foco em pílula clara com ícone e texto escuros. Ordem vertical: menu › destaque › Novidades › Continuar. As fileiras sobem para onde ficavam os blocos. Novo ícone `images/icon_home.png`.
- **Destaque acompanha o pôster em foco:** parar 0,3 s sobre um pôster de "Novidades para você" leva o título ao destaque (com a mesma busca de imagem larga do `VodInfoService`); a rotação automática para até a lista ser recarregada. Moldura de foco das fileiras em branco.
- **Filmes e Séries:** a faixa com o título em foco (nome e dados) sai do rodapé e fica acima da grade. Categorias num trilho sem borda; foco em pílula clara com texto escuro, categoria selecionada com fundo elevado e marcador ciano.
- **Player:** relógio no topo à direita e, em filmes e episódios, "termina às HH:MM" (no lugar do selo "ELVANOQ PLAY"). Controles em pílulas translúcidas, com o foco claro andando sobre elas. Ao abrir filme ou episódio, a capa já baixada na tela anterior aparece na hora, com véu, título e uma linha fina animada, até o primeiro quadro (campo `coverUrl`, preenchido pelo `AppShell`; ao vivo e trailer não usam).

## 1.1.7 (build 7)

Paridade com a Samsung MSX e a LG 1.1.6 (correção "Carregando") e 1.1.8.

- **Canais e vídeos que ficavam em "Carregando":** quando o servidor segura a conexão (limite de conexões, canal fora do ar), a Roku podia ficar carregando sem fim, porque a retomada automática só começa depois que o vídeo anda. Agora, se não começar a tocar em 12 s no ao vivo ou 30 s em filmes e episódios, conta como falha: a 1ª tentativa troca TS ↔ HLS (no modo Automático), depois reabre até 2 vezes e mostra "O canal não abriu" / "O vídeo não abriu" com Tentar. No rever, passa ao próximo formato. Pausar durante a abertura não conta.
- **Troca de formato mais rápida:** no ao vivo sem formato lembrado na lista (modo Automático), a primeira troca TS ↔ HLS acontece em 6 s.
- **Prévia → tela cheia em listas com 1 conexão:** com a prévia tocando, a TV ao Vivo espera 1,2 s depois de parar a prévia para abrir o canal em tela cheia, para o servidor soltar a conexão da prévia.
- **Novidades para você com os lançamentos de verdade:** nas listas Xtream, a fileira passa a usar a categoria do servidor com nome de lançamentos (ex.: "Lançamentos", "Novidades", "Recentes", "Adicionados"; categorias adultas ficam de fora). Sem uma, segue a primeira categoria, como antes. A fileira não mistura mais as categorias abertas durante a navegação, então não muda enquanto você explora Filmes e Séries.

## 1.1.6 (build 6)

Paridade com o Android 2.17.45 e 2.17.48.

- **Barra de tempo com foco** (filmes, episódios e rever): com a tela limpa, ◀/▶ já voltam e avançam; com os controles na tela, Cima leva o foco para a barra (bolinha branca, barra mais grossa) e Baixo volta para os botões. Passo de 10 s com aceleração ao apertar seguido (até 0,7 s entre toques): ×3 a partir do 4º toque e ×6 a partir do 7º. Os toques se acumulam num destino mostrado na barra e o salto é aplicado uma vez, 0,6 s depois do último toque (um seek por toque fazia a Roku bufferizar a cada passo). Trocar de direção recomeça no passo de 10 s. OK na barra aplica na hora (ou pausa/continua, se não houver salto pendente). ⏪/⏩ usam a mesma aceleração. Ao vivo não muda (Cima/Baixo continuam trocando de canal).
- **Capas no tamanho do uso e do aparelho** (`sizedImageFor`, `source/ImageSize.brs`): pôster w342, detalhes w500, fundo w1280 e episódios w300; nos Roku de entrada (gráfico DirectFB ou interface 720p) w185, w342, w780 e w185. Passa a valer também na tela de detalhes (pôster e fundo vindos da lista) e nas imagens dos episódios, que antes vinham no tamanho do servidor (às vezes `original`). Logos de outros servidores sem mudança.

## 1.1.5 (build 5)

- **Início com duas fileiras:** "Novidades para você" e "Continuar assistindo".
- **Ajustes > Conta:** exclui os dados de acesso desta TV (lista e login) e volta para a tela de entrada, com o aviso "Login excluído. Entre novamente para continuar."
- O revert #11 (09/11) desfez duas mudanças da 1.1.4: o aviso "N de M títulos" nas categorias com mais de 5.000 itens e o limite do cache de categorias pela memória da Roku. Os ids estáveis e a busca com acentos continuam.

## 1.1.4 (build 4)

Correções e desempenho da auditoria técnica de 08/11/2026.

- **Ids estáveis (Xtream):** canais passam a ser `xtream:<stream_id>` e filmes `movie:<stream_id>`, como na LG e no Samsung. Antes o canal usava o `tvg_id` (as versões HD/FHD/SD do mesmo canal dividiam favorito e bloqueio) e o filme usava categoria + título (filmes com o mesmo nome dividiam o progresso; renomear a categoria no painel perdia o favorito). Favoritos, Minha Lista, Continuar assistindo e histórico salvos são convertidos na primeira leitura pelo `sid` guardado (`migrateLocalItemIds`, `source/LocalState.brs`). Listas M3U não mudam. O deep link `movie:<stream_id>` passa a achar o filme direto.
- **Categoria acima do limite:** quando o servidor tem mais de 5.000 títulos numa categoria, a grade mostra "5000 de N títulos (use a busca para os demais)" em vez de cortar sem aviso.
- **Cache de categorias pela memória da Roku:** ~6 mil itens em modelos de entrada, 12 mil nos médios (como antes) e 25 mil nos mais fortes, pelo `GetChannelMemoryLimit()`.
- **Busca:** o arquivo é lido em blocos que terminam num byte ASCII, sem cortar letras acentuadas ao meio (itens com "ç", "ã" etc. na borda do bloco sumiam da busca).

## 1.1.3 (build 3)

A Roku Store mostra a versão como major.minor.build (1.1.3). Os itens abaixo foram desenvolvidos como "1.1.1" e saem como 1.1.3.

- **Nova tela de ativação** no padrão do login do Android 2.17.23 (a mesma da LG 1.1.1). Tem logo com slogan, fundo novo, relógio, os três passos e o código da TV em destaque. O botão branco "Entrar com código do servidor" ganhou dois atalhos: "Verificar ativação" (consulta o Portal na hora) e "Como ativar" (aviso padrão da Roku com os passos). O QR do Portal ficou maior (módulos de 8 px, centralizado) e o rodapé mostra o status e a versão. Setas escolhem o botão; OK continua abrindo o teclado do código do servidor.
- Sem chave do aparelho na tela; o Portal vincula pelo código da TV.
- Versão exibida no app vem de `version_name` no manifest.
- **Desempenho do player** (mesmas correções do Android 2.17.25, para aparelhos fracos):
  - A retomada automática só é armada depois que o vídeo começa a andar, com limites de 20 s no ao vivo e 30 s em filmes e episódios. Um servidor lento na abertura não é mais reiniciado em ciclo.
  - Menos trabalho por segundo: a posição do vídeo é notificada a cada 30 s no ao vivo e 5 s em filmes (1 s só quando há "Pular abertura"), e a barra de tempo só é redesenhada com os controles visíveis. O progresso continua salvo a cada 30 s.
- **Voltar no player** (Android 2.17.29 e 2.17.30):
  - Com os controles na tela, Voltar primeiro fecha os controles. Com a tela limpa, Voltar sai do player. Vale para ao vivo, filmes e séries.
  - Ao sair do ao vivo, a lista de canais volta com o canal que estava tocando selecionado (inclusive depois de canal +/-), e a prévia continua nele.
  - O Roku não tinha confirmação de saída nem grade de canais no player, então nada a remover.
- **Correção: ao vivo reabrindo sozinho** (tela preta e volta). O campo `position` do Video só é atualizado no `notificationInterval`. Com 30 s no ao vivo, a posição parecia parada e a retomada automática (20 s) reabria o canal que estava tocando normalmente. Agora o intervalo é de 4 s (1 s com "Pular abertura"), bem abaixo dos limites de 20/30 s.
- **Busca na TV ao Vivo** (igual ao Android): campo "Pesquisar categoria" no topo da coluna de categorias e "Pesquisar canais" no topo da coluna de canais. Suba da primeira linha até o campo e aperte OK para abrir o teclado da Roku ("Pesquisar", "Limpar" ou "Cancelar"). As categorias são filtradas pelo nome (Todas e Favoritos ficam sempre no topo). Os canais da categoria aberta são filtrados pelo nome ou pelo programa atual do guia, com a contagem "N de M". O filtro de canais continua ao trocar de categoria. Na coluna de canais agora cabem 13 linhas.
- **Fluidez em aparelhos simples** (prompt 1.1.0 revisado, paridade com o Android 2.17.21 a 2.17.28):
  - A prévia do guia agora é parada e descarregada (`control = "stop"` e `content = invalid`) ao abrir o player, o rever ou sair da aba.
  - Listas grandes: a resposta bruta de `get_live_streams`, `get_vod_streams`, `get_series` e das categorias é solta logo depois de montar os itens. Os links da API e dos episódios de série deixaram de ser repetidos em cada item; são montados ao abrir a série.
  - Player: com os controles ocultos, a posição chega a cada 5 s (filmes) ou 30 s (ao vivo); com os controles visíveis, a cada segundo.
- **Resposta mais rápida** (testes no aparelho em 06/11):
  - Filme ou episódio retomado começa direto no ponto salvo (`PlayStart`), sem abrir do início e pular depois, o que bufferizava duas vezes. Vale também para a reconexão automática e para a troca de formato.
  - Imagens no tamanho da tela: capas do TMDB nas grades pedidas em `w342` (antes podiam vir em `original`), destaque do Início em `w1280`, pôster dos detalhes em `w500` em vez de `w780`, e todas decodificadas no tamanho exibido (`loadWidth`/`loadHeight`), inclusive os logos dos canais. Some o aviso "texture larger than the UI resolution" e cai o uso de memória.
  - Não portado: o limite de buffer do Android (o Roku não expõe tamanho de buffer; o sistema já gerencia). A prévia do ao vivo já era parada (`control = "stop"`, que libera o decodificador) ao abrir o player, o rever e ao sair da aba.

## 1.1.0 (build 2) — atualização de dezembro

- **Retomada automática quando o vídeo trava.** A cada 4 s o player confere se a posição avançou. Sem avanço por 12 s no ao vivo ou 20 s em filme/episódio (carregando ou tocando), o mesmo conteúdo é reaberto; filme e episódio voltam ao último ponto. No máximo 3 tentativas seguidas, com o aviso "O sinal parou de chegar. Reconectando…"; depois disso, tela de erro com "Tentar". O contador zera quando o vídeo volta a avançar e o timer para ao sair do player. Quedas por erro de rede também esperam mais entre as tentativas (ao vivo 3/6/9 s, filme 5/10/15 s).
- **Formato do ao vivo lembrado por lista.** Em "Automático", o formato que abriu de fato (HLS ou TS) fica gravado em `liveFormat_<lista>` e é usado primeiro nas próximas aberturas e trocas de canal. Nova opção Ajustes > Formato do ao vivo (Automático, HLS, TS); a escolha manual sempre vence.
- **Rever programas.** Em canais com `tv_archive=1` e `tv_archive_duration>0`, a tecla Replay na TV ao Vivo abre os programas passados do guia. São tentados três formatos de link (timeshift `.m3u8`, timeshift `.ts` com data local e `timeshift.php`). Se nenhum abrir: "Este programa não está disponível para rever." Não cai para o ao vivo.
- **Proteção automática de conteúdo adulto.** Categorias com xxx, porn…, adulto(s)/adulta(s)/adult(s), hentai, erótic…, playboy, sexy hot, nsfw, +18 ou 18+ pedem o PIN sem configuração. Nova opção "Proteger conteúdo adulto" (ligada por padrão). Essas categorias aparecem como "Automática"; liberar grava a exceção `!<nome>` na lista de bloqueios da lista ativa, e liberar de novo volta à regra automática. A contagem de protegidas inclui as automáticas.
- **Categorias visíveis.** Nova tela em Ajustes com abas Ao vivo, Filmes e Séries (Visível/Oculta, OK alterna). Categorias ocultas somem da coluna de categorias, de "Todos", das grades, do Início e da busca. Gravado por lista no registry; nada é apagado. Filtro por assocarray, sem laços aninhados.
- **Novo visual de Ajustes.** Menu com grupos (Proteção e lista, Reprodução, Aplicativo), Controle parental, Categorias visíveis e Sobre com fundo `elvanoq-login-tv-backdrop.jpg`, rótulos de grupo em maiúsculas, foco azul e selos de estado (Bloqueada, Livre, Automática, Visível, Oculta).
- Privacidade: mensagens de erro do vídeo não mostram mais o texto do servidor (só o código); logs sem URLs ou credenciais.

## 1.0.1 (build 1)

- Ajustes de certificação da Roku Store: `rsg_version=1.3`, `supports_input_launch=1`, deep links, `roAppMemoryMonitor`, beacons de lançamento, e-mail pela Roku (RFI), diálogos padrão.

## 1.0.0

- Primeira versão: ativação pelo Portal, TV ao vivo com guia, filmes, séries, busca, Minha Lista e controle parental.

