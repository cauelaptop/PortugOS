programa
{
  inclua biblioteca Texto --> txt
  inclua biblioteca Util --> u
  inclua biblioteca Matematica --> mat
  inclua biblioteca Calendario --> cal

  // --- BANCO DE DADOS DE USUÁRIOS E PROGRESSO (XP) ---
  cadeia banco_usuarios[10] = {"admin", "", "", "", "", "", "", "", "", ""}
  cadeia banco_senhas[10]   = {"1234", "", "", "", "", "", "", "", "", ""}
  logico eh_admin[10]       = {verdadeiro, falso, falso, falso, falso, falso, falso, falso, falso, falso}
  inteiro xp_usuarios[10]   = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
  inteiro total_usuarios    = 1
  cadeia usuario_logado     = ""

  // --- SISTEMA, TEMAS E HARDWARE VIRTUAL ---
  inteiro tema_ui    = 1   // 1 = Clássico Duplo | 2 = Minimalista | 3 = Retrô Hacker
  logico modo_turbo  = falso
  inteiro tempo_boot = 0
  inteiro recorde_adivinhacao = 999

  // --- SISTEMA DE ARQUIVOS VIRTUAL (40 SLOTS) ---
  cadeia nomes_arquivos[40]
  cadeia conteudos_arquivos[40]
  cadeia donos_arquivos[40]
  logico eh_zip[40]
  cadeia senhas_arquivos[40]
  inteiro total_arquivos = 0

  // --- AGENDA DE CONTATOS ---
  cadeia agenda_nomes[20]
  cadeia agenda_fones[20]
  cadeia agenda_donos[20]
  inteiro total_contatos = 0

  // --- COFRE DE SENHAS ---
  cadeia cofre_servicos[20]
  cadeia cofre_senhas_salvas[20]
  cadeia cofre_donos[20]
  inteiro total_cofre = 0

  // --- LISTA DE TAREFAS (TO-DO) ---
  cadeia tarefas_texto[30]
  logico tarefas_feita[30]
  cadeia tarefas_dono[30]
  inteiro total_tarefas = 0

  // --- CORREIO INTERNO (PORTUMAIL) ---
  cadeia mail_remetente[30]
  cadeia mail_destinatario[30]
  cadeia mail_assunto[30]
  cadeia mail_corpo[30]
  logico mail_lido[30]
  inteiro total_mails = 0

  // --- HISTÓRICO DA CALCULADORA ---
  cadeia calc_historico[10]
  inteiro calc_total_hist = 0

  // --- SISTEMA DE WI-FI ---
  logico wifi_conectado = falso
  cadeia rede_atual = ""
  cadeia redes_disponiveis[4] = {"PortugOS_Net", "Gato_Net", "Fibra_Rapida", "Cafe_Free"}
  cadeia senhas_wifi[4]       = {"portugaSO12345", "SrBolasdePelo6767", "velocidade1239002veloz", ""}

  // --- BANCO DE DADOS DE JOGOS E CHEATS ---
  cadeia forca_palavras[20] = {
      "COMPUTADOR", "PORTUGOL", "PROGRAMADOR", "TECLADO", "ALGORITMO",
      "MOUSE", "MONITOR", "INTERNET", "SISTEMA", "SOFTWARE",
      "HARDWARE", "PROCESSADOR", "MEMORIA", "PLACA", "VIDEO",
      "REDE", "SERVIDOR", "ARQUIVO", "PASTA", "HACKER"
  }
  logico cheat_forca  = falso
  logico cheat_quiz   = falso
  logico cheat_genius = falso

  cadeia quiz_perguntas[200]
  cadeia quiz_opcoes[200][3]
  inteiro quiz_gabarito[200]
  inteiro total_bd_quiz = 0

  // --- MEMÓRIA DO VISUAL SHIDO CODES (RUNTIME) ---
  cadeia vsc_var_nomes[50]
  cadeia vsc_var_tipos[50]
  cadeia vsc_var_valores[50]
  inteiro vsc_total_vars = 0

  // --- BUFFERS DO PORTUPOINT PRO (EDITOR DE SLIDES) ---
  cadeia sld_titulos[15]
  cadeia sld_l1[15]
  cadeia sld_l2[15]
  cadeia sld_l3[15]
  inteiro sld_qtd = 0
  inteiro sld_tema = 1

  // --- SISTEMA DE LEMBRETES DO CALENDÁRIO ---
  cadeia lembretes_textos[20]
  inteiro lembretes_dias[20]
  inteiro lembretes_meses[20]
  cadeia lembretes_donos[20]
  inteiro total_lembretes = 0

  // =========================================================================
  //                    UTILITÁRIOS DE TEXTO, NÚMERO E UI
  // =========================================================================

  funcao pausa_ms(inteiro ms)
  {
    se (modo_turbo) {
      u.aguarde(ms / 4)
    } senao {
      u.aguarde(ms)
    }
  }

  funcao pausar()
  {
    cadeia p
    escreva("\nPressione ENTER para continuar...")
    leia(p)
  }

  funcao cadeia aparar(cadeia s)
  {
    inteiro tam = txt.numero_caracteres(s)
    se (tam == 0) { retorne "" }

    inteiro ini = 0
    logico continuar = verdadeiro
    enquanto (continuar) {
      se (ini < tam) {
        cadeia c = txt.extrair_subtexto(s, ini, ini + 1)
        se (c == " " ou c == "\t") { ini++ }
        senao { continuar = falso }
      } senao {
        continuar = falso
      }
    }

    se (ini >= tam) { retorne "" }

    inteiro fim = tam - 1
    continuar = verdadeiro
    enquanto (continuar) {
      se (fim >= ini) {
        cadeia c = txt.extrair_subtexto(s, fim, fim + 1)
        se (c == " " ou c == "\t") { fim-- }
        senao { continuar = falso }
      } senao {
        continuar = falso
      }
    }

    retorne txt.extrair_subtexto(s, ini, fim + 1)
  }

  funcao logico eh_numero(cadeia s)
  {
    s = aparar(s)
    inteiro tam = txt.numero_caracteres(s)
    se (tam == 0) { retorne falso }
    inteiro pontos = 0

    para (inteiro i = 0; i < tam; i++) {
      cadeia c = txt.extrair_subtexto(s, i, i + 1)
      se (c == "-" e i == 0 e tam > 1) {
        // sinal negativo permitido no início
      } senao se (c == "." e pontos == 0) {
        pontos++
      } senao se (c == "0" ou c == "1" ou c == "2" ou c == "3" ou c == "4" ou c == "5" ou c == "6" ou c == "7" ou c == "8" ou c == "9") {
        // dígito válido
      } senao {
        retorne falso
      }
    }
    retorne verdadeiro
  }

  funcao real texto_para_real(cadeia s)
  {
    s = aparar(s)
    inteiro tam = txt.numero_caracteres(s)
    real sinal = 1.0, parte_int = 0.0, parte_dec = 0.0, div_dec = 10.0
    logico achou_ponto = falso

    para (inteiro i = 0; i < tam; i++) {
      cadeia c = txt.extrair_subtexto(s, i, i + 1)
      se (c == "-" e i == 0) {
        sinal = -1.0
      } senao se (c == ".") {
        achou_ponto = verdadeiro
      } senao {
        real d = 0.0
        se (c == "1") { d = 1.0 }
        senao se (c == "2") { d = 2.0 }
        senao se (c == "3") { d = 3.0 }
        senao se (c == "4") { d = 4.0 }
        senao se (c == "5") { d = 5.0 }
        senao se (c == "6") { d = 6.0 }
        senao se (c == "7") { d = 7.0 }
        senao se (c == "8") { d = 8.0 }
        senao se (c == "9") { d = 9.0 }

        se (nao achou_ponto) {
          parte_int = (parte_int * 10.0) + d
        } senao {
          parte_dec = parte_dec + (d / div_dec)
          div_dec = div_dec * 10.0
        }
      }
    }
    retorne sinal * (parte_int + parte_dec)
  }

  funcao cadeia limpar_separadores_slide(cadeia s)
  {
    cadeia r = txt.substituir(s, "|", "/")
    r = txt.substituir(r, "@", "(a)")
    r = txt.substituir(r, "#", "-")
    retorne r
  }

  funcao cadeia obter_patente(inteiro xp)
  {
    se (xp >= 1000) { retorne "Mestre Portugol" }
    senao se (xp >= 600) { retorne "Arquiteto" }
    senao se (xp >= 300) { retorne "Engenheiro" }
    senao se (xp >= 100) { retorne "Programador" }
    retorne "Iniciante"
  }

  funcao ganhar_xp(inteiro qtd)
  {
    inteiro id = obter_indice_usuario(usuario_logado)
    se (id != -1 e qtd > 0) {
      xp_usuarios[id] = xp_usuarios[id] + qtd
    }
  }

  funcao inteiro contar_nao_lidos(cadeia user)
  {
    inteiro c = 0
    para (inteiro i = 0; i < total_mails; i++) {
      se (mail_destinatario[i] == user e mail_lido[i] == falso) { c++ }
    }
    retorne c
  }

  funcao inteiro contar_tarefas_pendentes(cadeia user)
  {
    inteiro c = 0
    para (inteiro i = 0; i < total_tarefas; i++) {
      se (tarefas_dono[i] == user e tarefas_feita[i] == falso) { c++ }
    }
    retorne c
  }

  // --- COMPONENTES VISUAIS COM TEMA DINÂMICO ---
  funcao linha_topo()
  {
    se (tema_ui == 1)      { escreva("╔══════════════════════════════════════════════════════════════╗\n") }
    senao se (tema_ui == 2){ escreva("┌──────────────────────────────────────────────────────────────┐\n") }
    senao                  { escreva("+==============================================================+\n") }
  }

  funcao linha_meio()
  {
    se (tema_ui == 1)      { escreva("╠══════════════════════════════════════════════════════════════╣\n") }
    senao se (tema_ui == 2){ escreva("├──────────────────────────────────────────────────────────────┤\n") }
    senao                  { escreva("+--------------------------------------------------------------+\n") }
  }

  funcao linha_base()
  {
    se (tema_ui == 1)      { escreva("╚══════════════════════════════════════════════════════════════╝\n") }
    senao se (tema_ui == 2){ escreva("└──────────────────────────────────────────────────────────────┘\n") }
    senao                  { escreva("+==============================================================+\n") }
  }

  funcao cadeia b_esq()
  {
    se (tema_ui == 1) { retorne "║ " }
    senao se (tema_ui == 2) { retorne "│ " }
    retorne "| "
  }

  funcao barra_carregamento(cadeia titulo, inteiro tempo_total)
  {
    inteiro passo = tempo_total / 10
    para (inteiro i = 1; i <= 10; i++) {
      limpa()
      escreva("\n")
      linha_topo()
      escreva(b_esq(), titulo, "\n")
      linha_meio()
      escreva(b_esq(), "[")
      para (inteiro b = 1; b <= 10; b++) {
        se (b <= i) { escreva("███") } senao { escreva("░░░") }
      }
      escreva("] ", i * 10, "%\n")
      linha_base()
      pausa_ms(passo)
    }
  }

  funcao barra_status()
  {
    inteiro id = obter_indice_usuario(usuario_logado)
    inteiro h = cal.hora_atual(falso)
    inteiro m = cal.minuto_atual()

    linha_topo()
    escreva(b_esq(), "USER: ", usuario_logado)
    se (id != -1 e eh_admin[id]) { escreva(" [ADM]") }
    se (id != -1) { escreva(" | ", obter_patente(xp_usuarios[id]), " (", xp_usuarios[id], " XP)") }
    escreva(" | ")
    se (h < 10) { escreva("0") } escreva(h, ":")
    se (m < 10) { escreva("0") } escreva(m, "\n")

    escreva(b_esq(), "WI-FI: ")
    se (wifi_conectado) { escreva(rede_atual) } senao { escreva("OFF") }
    escreva(" | DISCO: ", total_arquivos, "/40 | TAREFAS: ", contar_tarefas_pendentes(usuario_logado), " | MAILS: ", contar_nao_lidos(usuario_logado), "\n")
    linha_base()
  }

  funcao cabecalho(cadeia titulo)
  {
    limpa()
    barra_status()
    escreva(" >> ", titulo, "\n")
    linha_meio()
  }

  // =========================================================================
  //                           BIOS, BOOT E LOGIN
  // =========================================================================

  funcao logico tela_boot()
  {
    inteiro opcao_boot

    enquanto (verdadeiro)
    {
      limpa()
      escreva("╔══════════════════════════════════════════════════════════════╗\n")
      escreva("║   ____            _               ___  ____                  ║\n")
      escreva("║  |  _ \\ ___  _ __| |_ _   _  __ _/ _ \\/ ___|   v4.0 PRO      ║\n")
      escreva("║  | |_) / _ \\| '__| __| | | |/ _` | | | \\___ \\                ║\n")
      escreva("║  |  __/ (_) | |  | |_| |_| | (_| | |_| |___) |               ║\n")
      escreva("║  |_|   \\___/|_|   \\__|\\__,_|\\__, |\\___/|____/                ║\n")
      escreva("║                             |___/    BIOS SETUP UTILITY      ║\n")
      escreva("╠══════════════════════════════════════════════════════════════╣\n")
      escreva("║  [1] Iniciar PortugOS 4.0 Normalmente                        ║\n")
      escreva("║  [2] Iniciar em Modo Turbo (Animações Rápidas)               ║\n")
      escreva("║  [3] Diagnóstico de Hardware (POST)                          ║\n")
      escreva("║  [4] Desligar a Máquina                                      ║\n")
      escreva("╚══════════════════════════════════════════════════════════════╝\n")
      escreva("Escolha uma opção: ")
      leia(opcao_boot)

      se (opcao_boot == 1) {
        modo_turbo = falso
        barra_carregamento("Carregando Núcleo PortugOS 4.0 Pro...", 1400)
        retorne verdadeiro
      }
      senao se (opcao_boot == 2) {
        modo_turbo = verdadeiro
        barra_carregamento("Boot Rápido - Modo Turbo Ativo...", 500)
        retorne verdadeiro
      }
      senao se (opcao_boot == 3) {
        limpa()
        linha_topo()
        escreva(b_esq(), "DIAGNÓSTICO DE HARDWARE (POST)\n")
        linha_meio()
        escreva(b_esq(), "CPU: PortuCPU V4 Multi-Core       [OK]\n") pausa_ms(300)
        escreva(b_esq(), "RAM: 8192 KB Verificados          [OK]\n") pausa_ms(300)
        escreva(b_esq(), "Disco Virtual: 40 Blocos Livres   [OK]\n") pausa_ms(300)
        escreva(b_esq(), "Motor Shido Codes v2.0 Runtime    [OK]\n") pausa_ms(300)
        escreva(b_esq(), "Motor PortuPoint Pro Slides       [OK]\n") pausa_ms(300)
        escreva(b_esq(), "Adaptador Wi-Fi: 4 Redes Visíveis [OK]\n")
        linha_base()
        pausar()
      }
      senao se (opcao_boot == 4) {
        escreva("\nDesligando a máquina...\n")
        u.aguarde(700)
        retorne falso
      }
      senao {
        escreva("\n[X] Opção inválida!\n")
        u.aguarde(900)
      }
    }
    retorne falso
  }

  funcao inicio()
  {
    tempo_boot = u.tempo_decorrido()
    logico iniciar_sistema = tela_boot()

    se (iniciar_sistema == verdadeiro)
    {
      carregar_banco_quiz()
      carregar_mail_boas_vindas()

      inteiro status_sistema = 1

      para (inteiro i = 0; i < 40; i++) {
        nomes_arquivos[i] = ""
        conteudos_arquivos[i] = ""
        donos_arquivos[i] = ""
        eh_zip[i] = falso
        senhas_arquivos[i] = ""
      }
      para (inteiro i = 0; i < 30; i++) {
        tarefas_feita[i] = falso
        mail_lido[i] = falso
      }

      enquanto (status_sistema == 1 ou status_sistema == 2)
      {
        se (status_sistema == 2) {
          barra_carregamento("Reiniciando PortugOS 4.0 Pro...", 1200)
          tempo_boot = u.tempo_decorrido()
          status_sistema = 1
        }

        se (fazer_login()) {
          status_sistema = executar_terminal()
        } senao {
          escreva("\n[!] Sistema bloqueado por excesso de tentativas.\n")
          status_sistema = 0
        }
      }
    }
    senao {
      escreva("\nOperação cancelada pelo usuário na BIOS.\n")
    }

    escreva("\n")
    linha_topo()
    escreva(b_esq(), "         [ PortugOS 4.0 Desligado ]\n")
    linha_base()
  }

  funcao carregar_mail_boas_vindas()
  {
    mail_remetente[0]    = "SISTEMA"
    mail_destinatario[0] = "admin"
    mail_assunto[0]      = "Novidades do PortugOS 4.0 Pro!"
    mail_corpo[0]        = "Teste o novo Visual Shido Codes (digite CODE) com interpretador real e o PortuPoint Pro (digite SLIDES) com temas e edição!"
    mail_lido[0]         = falso
    total_mails          = 1
  }

  funcao carregar_banco_quiz()
  {
    quiz_perguntas[0] = "O que significa HTML?"
    quiz_opcoes[0][0] = "1. HyperText Markup Language"
    quiz_opcoes[0][1] = "2. HighText Machine Language"
    quiz_opcoes[0][2] = "3. Hyperlink Text Mode Logic"
    quiz_gabarito[0] = 1

    quiz_perguntas[1] = "Qual é o processador principal do computador?"
    quiz_opcoes[1][0] = "1. Memória RAM"
    quiz_opcoes[1][1] = "2. CPU"
    quiz_opcoes[1][2] = "3. Placa de Vídeo"
    quiz_gabarito[1] = 2

    quiz_perguntas[2] = "Qual estrutura repete instruções em Portugol?"
    quiz_opcoes[2][0] = "1. escolha / caso"
    quiz_opcoes[2][1] = "2. se / senao"
    quiz_opcoes[2][2] = "3. enquanto / para"
    quiz_gabarito[2] = 3

    quiz_perguntas[3] = "Qual tipo de dado armazena números decimais?"
    quiz_opcoes[3][0] = "1. real"
    quiz_opcoes[3][1] = "2. inteiro"
    quiz_opcoes[3][2] = "3. logico"
    quiz_gabarito[3] = 1

    quiz_perguntas[4] = "O que faz a função limpa()?"
    quiz_opcoes[4][0] = "1. Apaga variáveis"
    quiz_opcoes[4][1] = "2. Limpa a tela do console"
    quiz_opcoes[4][2] = "3. Desliga o sistema"
    quiz_gabarito[4] = 2

    quiz_perguntas[5] = "Quantos bits existem em 1 Byte?"
    quiz_opcoes[5][0] = "1. 4 bits"
    quiz_opcoes[5][1] = "2. 8 bits"
    quiz_opcoes[5][2] = "3. 16 bits"
    quiz_gabarito[5] = 2

    quiz_perguntas[6] = "Qual protocolo é usado para navegar em sites seguros?"
    quiz_opcoes[6][0] = "1. FTP"
    quiz_opcoes[6][1] = "2. SMTP"
    quiz_opcoes[6][2] = "3. HTTPS"
    quiz_gabarito[6] = 3

    quiz_perguntas[7] = "O que é um algoritmo?"
    quiz_opcoes[7][0] = "1. Sequência lógica de passos para resolver um problema"
    quiz_opcoes[7][1] = "2. Um componente físico da placa-mãe"
    quiz_opcoes[7][2] = "3. Um vírus de computador"
    quiz_gabarito[7] = 1

    quiz_perguntas[8] = "Qual sistema numérico os computadores usam internamente?"
    quiz_opcoes[8][0] = "1. Decimal (0 a 9)"
    quiz_opcoes[8][1] = "2. Binário (0 e 1)"
    quiz_opcoes[8][2] = "3. Romano (I, V, X)"
    quiz_gabarito[8] = 2

    quiz_perguntas[9] = "O que significa a sigla RAM?"
    quiz_opcoes[9][0] = "1. Read Always Memory"
    quiz_opcoes[9][1] = "2. Rapid Action Machine"
    quiz_opcoes[9][2] = "3. Random Access Memory"
    quiz_gabarito[9] = 3

    quiz_perguntas[10] = "Qual estrutura armazena vários valores do mesmo tipo em sequência?"
    quiz_opcoes[10][0] = "1. Vetor (Array)"
    quiz_opcoes[10][1] = "2. Condicional"
    quiz_opcoes[10][2] = "3. Operador Lógico"
    quiz_gabarito[10] = 1

    quiz_perguntas[11] = "Em lógica booleana, qual o resultado de (verdadeiro E falso)?"
    quiz_opcoes[11][0] = "1. verdadeiro"
    quiz_opcoes[11][1] = "2. falso"
    quiz_opcoes[11][2] = "3. nulo"
    quiz_gabarito[11] = 2

    total_bd_quiz = 12
  }

  funcao inteiro obter_indice_usuario(cadeia nome)
  {
    para (inteiro i = 0; i < total_usuarios; i++) {
      se (banco_usuarios[i] == nome) { retorne i }
    }
    retorne -1
  }

  funcao logico fazer_login()
  {
    cadeia user, pass
    inteiro tentativas = 0
    logico sucesso_login = falso

    enquanto (tentativas < 3)
    {
      limpa()
      linha_topo()
      escreva(b_esq(), "            PORTUGOS 4.0 PRO - LOGIN\n")
      linha_meio()
      escreva(b_esq(), "Conta padrão: usuario 'admin' | senha '1234'\n")
      escreva(b_esq(), "Tentativas restantes: ", 3 - tentativas, "\n")
      linha_base()
      escreva("\n  USUÁRIO > ") leia(user)
      escreva("  SENHA   > ") leia(pass)

      para (inteiro i = 0; i < total_usuarios; i++) {
        se (user == banco_usuarios[i] e pass == banco_senhas[i]) {
          usuario_logado = user
          sucesso_login = verdadeiro
          pare
        }
      }

      se (sucesso_login) {
        escreva("\n[+] Autenticando credenciais...")
        pausa_ms(800)
        limpa()
        retorne verdadeiro
      } senao {
        tentativas++
        escreva("\n[X] Login incorreto! Restam ", 3 - tentativas, " tentativa(s).\n")
        pausa_ms(1300)
      }
    }
    retorne falso
  }

  // =========================================================================
  //                           TERMINAL PRINCIPAL
  // =========================================================================

  funcao mostrar_neofetch()
  {
    inteiro id = obter_indice_usuario(usuario_logado)
    inteiro seg_ligado = (u.tempo_decorrido() - tempo_boot) / 1000
    cadeia nome_tema = "Clássico Duplo"
    se (tema_ui == 2) { nome_tema = "Minimalista" }
    senao se (tema_ui == 3) { nome_tema = "Retrô Hacker" }

    escreva("\n")
    escreva("   ╔═══════════╗   ", usuario_logado, "@PortugOS\n")
    escreva("   ║   ____    ║   ─────────────────────────────\n")
    escreva("   ║  |  _ \\   ║   SO:      PortugOS 4.0 Pro\n")
    escreva("   ║  | |_) |  ║   CPU:     PortuCPU V4 Multi-Core\n")
    escreva("   ║  |  __/   ║   RAM:     8192 KB\n")
    escreva("   ║  |_| 4.0  ║   Tema UI: ", nome_tema, "\n")
    escreva("   ╚═══════════╝   Uptime:  ", seg_ligado, "s\n")
    escreva("                   Disco:   ", total_arquivos, "/40 arquivos\n")
    escreva("                   Patente: ", obter_patente(xp_usuarios[id]), " (", xp_usuarios[id], " XP)\n")
    escreva("                   Wi-Fi:   ")
    se (wifi_conectado) { escreva(rede_atual, " [ONLINE]\n\n") } senao { escreva("Desconectado\n\n") }
  }

  funcao inteiro executar_terminal()
  {
    cadeia comando = ""
    cadeia cmd_upper = ""

    limpa()
    barra_status()
    escreva("\nOlá, ", usuario_logado, "! Digite HELP para ver todos os comandos e atalhos.\n")
    se (contar_nao_lidos(usuario_logado) > 0) {
      escreva("[!] Você tem ", contar_nao_lidos(usuario_logado), " mensagem(ns) nova(s) no PortuMail (digite MAIL).\n")
    }
    escreva("\n")

    enquanto (cmd_upper != "SAIR" e cmd_upper != "DESLIGAR" e cmd_upper != "REINICIAR")
    {
      escreva("[", usuario_logado, "@PortugOS] C:\\> ")
      leia(comando)
      cmd_upper = txt.caixa_alta(aparar(comando))

      // --- COMANDOS SECRETOS E CHEATS ---
      se (txt.posicao_texto("CRACK DEATH INTERNET -1.3.8.9.0.0.2:", cmd_upper, 0) == 0)
      {
        logico achou_rede = falso
        inteiro indice_alvo = -1
        para (inteiro i = 0; i < 4; i++) {
          se (txt.posicao_texto(txt.caixa_alta(redes_disponiveis[i]), cmd_upper, 0) >= 0) {
            indice_alvo = i
            achou_rede = verdadeiro
            pare
          }
        }

        se (achou_rede) {
          escreva("\n[!] INTERCEPTANDO PACOTES DE: ", redes_disponiveis[indice_alvo], "...\n")
          pausa_ms(1000)
          para (inteiro linha = 0; linha < 5; linha++) {
            para (inteiro col = 0; col < 8; col++) {
              escreva(u.sorteia(0, 1), u.sorteia(0, 1), u.sorteia(0, 1), u.sorteia(0, 1), " ")
            }
            escreva("\n") pausa_ms(250)
          }

          cadeia charset[36] = {"A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z","0","1","2","3","4","5","6","7","8","9"}
          cadeia chave_gerada = ""
          para (inteiro c = 0; c < 16; c++) { chave_gerada = chave_gerada + charset[u.sorteia(0, 35)] }

          inteiro tent = 0
          logico ok = falso
          cadeia resp_h
          enquanto (tent < 3 e nao ok) {
            escreva("\n>> CHAVE INTERCEPTADA: [ ", chave_gerada, " ]\n")
            escreva("Digite a chave (", tent + 1, "/3): ") leia(resp_h)
            se (txt.caixa_alta(resp_h) == chave_gerada) { ok = verdadeiro }
            senao { tent++ escreva("[X] Chave incorreta.\n") }
          }

          se (ok) {
            escreva("\n>> ACESSO CONCEDIDO <<\n")
            escreva("Rede:  ", redes_disponiveis[indice_alvo], "\n")
            se (senhas_wifi[indice_alvo] == "") { escreva("Senha: [ REDE ABERTA ]\n\n") }
            senao { escreva("Senha: ", senhas_wifi[indice_alvo], "\n\n") }
          } senao {
            escreva("\n[!] INVASÃO DETECTADA. BLOQUEANDO SISTEMA...\n")
            u.aguarde(2000)
            retorne 0
          }
        } senao {
          escreva("\n[ERRO] Rede não encontrada.\n\n")
        }
      }
      senao se (txt.posicao_texto("CRACK DEATH USER:", cmd_upper, 0) == 0)
      {
        logico achou_u = falso
        cadeia nome_alvo = ""
        para (inteiro i = 0; i < total_usuarios; i++) {
          se (banco_usuarios[i] != "" e txt.posicao_texto(txt.caixa_alta(banco_usuarios[i]), cmd_upper, 16) >= 0) {
            achou_u = verdadeiro
            nome_alvo = banco_usuarios[i]
            pare
          }
        }

        se (achou_u) {
          se (txt.caixa_alta(nome_alvo) == txt.caixa_alta(usuario_logado)) {
            escreva("\n[ERRO] Você não pode hackear a si mesmo!\n\n")
          } senao {
            escreva("\n[!] INVADINDO DIRETÓRIO DE: ", txt.caixa_alta(nome_alvo), "...\n")
            pausa_ms(1000)
            cadeia charset_u[36] = {"A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","X","Y","Z","0","1","2","3","4","5","6","7","8","9"}
            cadeia chave_u = ""
            para (inteiro c = 0; c < 16; c++) { chave_u = chave_u + charset_u[u.sorteia(0, 35)] }

            inteiro tent = 0
            logico ok = falso
            cadeia resp_u
            enquanto (tent < 3 e nao ok) {
              escreva("\n>> CHAVE DE DISCO: [ ", chave_u, " ]\n")
              escreva("Digite a chave (", tent + 1, "/3): ") leia(resp_u)
              se (txt.caixa_alta(resp_u) == chave_u) { ok = verdadeiro }
              senao { tent++ escreva("[X] Chave incorreta.\n") }
            }

            se (ok) {
              escreva("\n>> VAZAMENTO DE ARQUIVOS DE ", txt.caixa_alta(nome_alvo), " <<\n")
              inteiro ach = 0
              para (inteiro i = 0; i < total_arquivos; i++) {
                se (donos_arquivos[i] == nome_alvo) {
                  ach++
                  escreva(" • ", nomes_arquivos[i])
                  se (eh_zip[i]) { escreva(" [ZIP | Senha: ", senhas_arquivos[i], "]\n") }
                  senao { escreva("\n   Conteúdo: ", conteudos_arquivos[i], "\n") }
                }
              }
              se (ach == 0) { escreva(" (Nenhum arquivo encontrado)\n") }
              escreva("\n")
            } senao {
              escreva("\n[!] ALERTA CRÍTICO! BLOQUEANDO...\n")
              u.aguarde(2000)
              retorne 0
            }
          }
        } senao { escreva("\n[ERRO] Usuário alvo não encontrado.\n\n") }
      }
      senao se (txt.posicao_texto("CHEAT GAME", cmd_upper, 0) >= 0)
      {
        se (txt.posicao_texto("FORCA", cmd_upper, 0) >= 0) {
          cheat_forca = verdadeiro
          escreva("\n[CHEAT ATIVADO] Dica secreta habilitada no Jogo da Forca!\n\n")
        } senao se (txt.posicao_texto("QUIZ", cmd_upper, 0) >= 0) {
          cheat_quiz = verdadeiro
          escreva("\n[CHEAT ATIVADO] Gabarito habilitado no Quiz de TI!\n\n")
        } senao se (txt.posicao_texto("GENIUS", cmd_upper, 0) >= 0) {
          cheat_genius = verdadeiro
          escreva("\n[CHEAT ATIVADO] Sequência permanente habilitada no Genius!\n\n")
        } senao {
          escreva("\n[ERRO] Tente: CHEAT GAME FORCA, CHEAT GAME QUIZ ou CHEAT GAME GENIUS.\n\n")
        }
      }
      senao se (cmd_upper == "GOD ADMIN USER 0.3.2.9.1.2.6")
      {
        para (inteiro i = 0; i < total_usuarios; i++) { eh_admin[i] = verdadeiro }
        escreva("\n[GOD MODE] Todos os usuários agora são ADMINISTRADORES!\n\n")
      }
      senao se (cmd_upper == "MATRIX")
      {
        limpa()
        para (inteiro i = 0; i < 120; i++) {
          escreva(u.sorteia(0, 1), " ", u.sorteia(0, 1), " ", u.sorteia(0, 1), " ", u.sorteia(0, 1), " ", u.sorteia(0, 1), " ")
          u.aguarde(10)
        }
        escreva("\n\nWake up, ", usuario_logado, "...\nThe Matrix has you.\n\n")
      }
      senao se (txt.posicao_texto("HELP", cmd_upper, 0) == 0 ou txt.posicao_texto("AJUDA", cmd_upper, 0) == 0)
      {
        escreva("\n")
        linha_topo()
        escreva(b_esq(), "             CENTRAL DE COMANDOS - PORTUGOS 4.0\n")
        linha_meio()
        escreva(b_esq(), "APPS      - Abrir suíte completa (15 aplicativos)\n")
        escreva(b_esq(), "JOGOS     - Abrir Fliperama PortugOS (8 jogos)\n")
        escreva(b_esq(), "CODE/IDE  - Atalho direto para Visual Shido Codes v2.0\n")
        escreva(b_esq(), "SLIDES    - Atalho direto para PortuPoint Pro\n")
        escreva(b_esq(), "TODO      - Atalho direto para Lista de Tarefas\n")
        escreva(b_esq(), "MAIL      - Atalho direto para PortuMail\n")
        escreva(b_esq(), "CALC      - Atalho direto para Calculadora\n")
        escreva(b_esq(), "CONFIG    - Configurações, Usuários, Wi-Fi e Temas\n")
        escreva(b_esq(), "TEMA      - Alternar tema visual da interface agora\n")
        escreva(b_esq(), "DIR       - Listar arquivos pessoais no disco\n")
        escreva(b_esq(), "NEOFETCH  - Mostrar logo ASCII e informações do sistema\n")
        escreva(b_esq(), "PING      - Testar rede Wi-Fi | USERS - Listar contas\n")
        escreva(b_esq(), "DATA/HORA | CLEAR | VER | CREDITOS | MATRIX\n")
        escreva(b_esq(), "LOGOUT    | REINICIAR | DESLIGAR\n")
        linha_base()
        escreva("\n")
      }
      senao se (cmd_upper == "BATATA") {
        escreva("\n")
        linha_topo()
        escreva(b_esq(), "Oh, doce batata de casca dourada,\n")
        escreva(b_esq(), "És a raiz que mais amo, minha eterna namorada.\n")
        escreva(b_esq(), "Seja frita, assada ou em um suave purê,\n")
        escreva(b_esq(), "Meu sistema operacional só funciona com você.\n")
        escreva(b_esq(), "Neste terminal frio, de zeros e um,\n")
        escreva(b_esq(), "Você é meu carboidrato, não há outro comum.\n")
        escreva(b_esq(), "Aceite, minha batata, esta humilde canção,\n")
        escreva(b_esq(), "Pois você hackeou o meu coração!\n")
        linha_base()
        escreva("\n")
      }
      senao se (cmd_upper == "NEOFETCH" ou cmd_upper == "PERFIL" ou cmd_upper == "INFO") {
        mostrar_neofetch()
      }
      senao se (cmd_upper == "TEMA") {
        tema_ui++
        se (tema_ui > 3) { tema_ui = 1 }
        limpa()
        barra_status()
        escreva("\n[+] Tema visual alternado com sucesso!\n\n")
      }
      senao se (cmd_upper == "PING") {
        se (wifi_conectado) {
          escreva("\nDisparando pacotes para portugos.net via ", rede_atual, "...\n")
          para (inteiro p = 1; p <= 4; p++) {
            pausa_ms(350)
            escreva("  Resposta ", p, ": bytes=32 tempo=", u.sorteia(8, 35), "ms TTL=56\n")
          }
          escreva("4 enviados, 4 recebidos, 0% de perda.\n\n")
        } senao {
          escreva("\n[X] Sem Wi-Fi! Conecte-se em CONFIG > Wi-Fi.\n\n")
        }
      }
      senao se (cmd_upper == "DATA" ou cmd_upper == "HORA") {
        inteiro h = cal.hora_atual(falso), m = cal.minuto_atual()
        escreva("\n[RELÓGIO] ", cal.dia_mes_atual(), "/", cal.mes_atual(), "/", cal.ano_atual(), " - ")
        se (h < 10) { escreva("0") } escreva(h, ":")
        se (m < 10) { escreva("0") } escreva(m, "\n\n")
      }
      senao se (cmd_upper == "USERS") {
        escreva("\n─── USUÁRIOS REGISTRADOS (", total_usuarios, "/10) ───\n")
        para (inteiro i = 0; i < total_usuarios; i++) {
          escreva(" • ", banco_usuarios[i], " | ", obter_patente(xp_usuarios[i]), " (", xp_usuarios[i], " XP)")
          se (eh_admin[i]) { escreva(" [ADMIN]") }
          escreva("\n")
        }
        escreva("\n")
      }
      senao se (cmd_upper == "VER") {
        escreva("PortugOS Versão 4.0.0 Pro - Núcleo Portugol\n\n")
      }
      senao se (cmd_upper == "CLEAR" ou cmd_upper == "LIMPAR") {
        limpa()
        barra_status()
        escreva("\n")
      }
      senao se (cmd_upper == "DIR") {
        escreva("\n Diretório C:\\USUARIOS\\", txt.caixa_alta(usuario_logado), "\\\n")
        escreva(" ──────────────────────────────────────────────\n")
        escreva("  [SISTEMA]              <DIR>\n")
        inteiro qtd = 0
        para (inteiro i = 0; i < total_arquivos; i++) {
          se (donos_arquivos[i] == usuario_logado) {
            qtd++
            se (eh_zip[i]) { escreva("  ", txt.caixa_alta(nomes_arquivos[i]), "   [ZIP]\n") }
            senao { escreva("  ", txt.caixa_alta(nomes_arquivos[i]), "   ", txt.numero_caracteres(conteudos_arquivos[i]), " bytes\n") }
          }
        }
        se (qtd == 0) { escreva("  (Nenhum arquivo pessoal encontrado)\n") }
        escreva(" ──────────────────────────────────────────────\n\n")
      }
      senao se (cmd_upper == "APP" ou cmd_upper == "APPS" ou cmd_upper == "APLICATIVOS") {
        abrir_aplicativos()
        limpa() barra_status() escreva("\nRetornou ao terminal principal.\n\n")
      }
      senao se (cmd_upper == "JOGO" ou cmd_upper == "JOGOS") {
        abrir_jogos()
        limpa() barra_status() escreva("\nSaiu do Fliperama PortugOS.\n\n")
      }
      senao se (cmd_upper == "CODE" ou cmd_upper == "IDE" ou cmd_upper == "SHIDO") {
        app_visual_shido_codes()
        limpa() barra_status() escreva("\n")
      }
      senao se (cmd_upper == "SLIDES" ou cmd_upper == "PORTUPOINT") {
        app_slides()
        limpa() barra_status() escreva("\n")
      }
      senao se (cmd_upper == "TODO" ou cmd_upper == "TAREFAS") {
        app_tarefas()
        limpa() barra_status() escreva("\n")
      }
      senao se (cmd_upper == "MAIL") {
        app_portumail()
        limpa() barra_status() escreva("\n")
      }
      senao se (cmd_upper == "CALC") {
        app_calculadora()
        limpa() barra_status() escreva("\n")
      }
      senao se (cmd_upper == "CONFIGURACOES" ou cmd_upper == "CONFIGURAÇÕES" ou cmd_upper == "CONFIG") {
        inteiro acao_config = abrir_configuracoes()
        se (acao_config == 1) { retorne 1 }
        senao se (acao_config == 2) { retorne 2 }
        senao { limpa() barra_status() escreva("\n") }
      }
      senao se (cmd_upper == "CREDITOS" ou cmd_upper == "CRÉDITOS") {
        escreva("\n")
        linha_topo()
        escreva(b_esq(), "              CRÉDITOS DO PORTUGOS 4.0 PRO\n")
        linha_meio()
        escreva(b_esq(), "Criador e Idealizador: Cauê Shishido\n")
        escreva(b_esq(), "Atualização 4.0 Pro:   Gemini AI\n")
        linha_base()
        escreva("\n")
      }
      senao se (cmd_upper == "LOGOUT") {
        escreva("Encerrando sessão de '", usuario_logado, "'...\n")
        pausa_ms(700)
        retorne 1
      }
      senao se (cmd_upper == "REINICIAR") {
        escreva("Reiniciando sistema...\n")
        pausa_ms(700)
        retorne 2
      }
      senao se (cmd_upper == "SAIR" ou cmd_upper == "DESLIGAR") {
        barra_carregamento("Encerrando serviços e desligando...", 900)
        limpa()
        retorne 0
      }
      senao {
        se (cmd_upper != "") {
          escreva("[X] Comando '", cmd_upper, "' desconhecido. Digite HELP para ver os comandos.\n\n")
        }
      }
    }
    retorne 0
  }

  // =========================================================================
  //                           MENU DE APLICATIVOS
  // =========================================================================

  funcao abrir_aplicativos()
  {
    inteiro opcao_app = 0
    enquanto (opcao_app != 16)
    {
      cabecalho("CENTRAL DE APLICATIVOS PORTUGOS (15 APPS)")
      escreva("  [CRIAÇÃO & CÓDIGO]               [PRODUTIVIDADE & SISTEMA]\n")
      escreva("   1. Visual Shido Codes (IDE)      9. Calendário e Lembretes\n")
      escreva("   2. PortuPoint Pro (Slides)      10. Lista de Tarefas (To-Do)\n")
      escreva("   3. Bloco de Notas (.txt)        11. PortuMail (E-mail Interno)\n")
      escreva("   4. Gerenciador de Arquivos      12. Agenda de Contatos\n")
      escreva("   5. PortuZIP (Compactador)       13. Cofre de Senhas\n")
      escreva("   6. Calculadora + Bhaskara       14. PortuMusic Player\n")
      escreva("   7. Conversor Científico         15. Monitor do Sistema\n")
      escreva("   8. Gráficos ASCII               16. Voltar ao Terminal\n")
      escreva("  * Dica: Cronômetro disponível em [7] ou menu interno da Calc!\n")
      linha_meio()
      escreva("Escolha um aplicativo: ")
      leia(opcao_app)

      escolha (opcao_app) {
        caso 1:  app_visual_shido_codes() pare
        caso 2:  app_slides() pare
        caso 3:  app_bloco_avancado() pare
        caso 4:  app_gerenciador_arquivos() pare
        caso 5:  app_portuzip() pare
        caso 6:  app_calculadora() pare
        caso 7:  app_conversor_e_cronometro() pare
        caso 8:  app_gerador_graficos() pare
        caso 9:  app_calendario() pare
        caso 10: app_tarefas() pare
        caso 11: app_portumail() pare
        caso 12: app_agenda() pare
        caso 13: app_cofre() pare
        caso 14: app_player_musica() pare
        caso 15: app_monitor_sistema() pare
        caso 16: escreva("\nVoltando ao terminal...\n") pausa_ms(400) pare
        caso contrario: escreva("\n[X] Opção inválida!\n") pausa_ms(900)
      }
    }
  }

  // =========================================================================
  //                    PORTUPOINT PRO (APP DE SLIDES TURBINADO)
  // =========================================================================

  funcao carregar_slides_para_buffer(inteiro id_arq)
  {
    sld_qtd = 0
    sld_tema = 1
    cadeia bruto = conteudos_arquivos[id_arq]
    inteiro tam = txt.numero_caracteres(bruto)
    inteiro inicio_dados = 0

    se (txt.posicao_texto("TEMA:", bruto, 0) == 0) {
      inteiro pos_hash = txt.posicao_texto("#", bruto, 0)
      se (pos_hash != -1) {
        cadeia t_str = txt.extrair_subtexto(bruto, 5, pos_hash)
        se (t_str == "2") { sld_tema = 2 }
        senao se (t_str == "3") { sld_tema = 3 }
        senao se (t_str == "4") { sld_tema = 4 }
        senao { sld_tema = 1 }
        inicio_dados = pos_hash + 1
      }
    }

    cadeia bloco = ""
    para (inteiro i = inicio_dados; i < tam; i++) {
      cadeia ch = txt.extrair_subtexto(bruto, i, i + 1)
      se (ch == "@") {
        se (sld_qtd < 15) {
          inteiro p1 = txt.posicao_texto("|", bloco, 0)
          se (p1 == -1) {
            sld_titulos[sld_qtd] = "Slide " + (sld_qtd + 1)
            sld_l1[sld_qtd] = bloco
            sld_l2[sld_qtd] = ""
            sld_l3[sld_qtd] = ""
          } senao {
            sld_titulos[sld_qtd] = txt.extrair_subtexto(bloco, 0, p1)
            inteiro p2 = txt.posicao_texto("|", bloco, p1 + 1)
            se (p2 == -1) {
              sld_l1[sld_qtd] = txt.extrair_subtexto(bloco, p1 + 1, txt.numero_caracteres(bloco))
              sld_l2[sld_qtd] = ""
              sld_l3[sld_qtd] = ""
            } senao {
              sld_l1[sld_qtd] = txt.extrair_subtexto(bloco, p1 + 1, p2)
              inteiro p3 = txt.posicao_texto("|", bloco, p2 + 1)
              se (p3 == -1) {
                sld_l2[sld_qtd] = txt.extrair_subtexto(bloco, p2 + 1, txt.numero_caracteres(bloco))
                sld_l3[sld_qtd] = ""
              } senao {
                sld_l2[sld_qtd] = txt.extrair_subtexto(bloco, p2 + 1, p3)
                sld_l3[sld_qtd] = txt.extrair_subtexto(bloco, p3 + 1, txt.numero_caracteres(bloco))
              }
            }
          }
          sld_qtd++
        }
        bloco = ""
      } senao {
        bloco = bloco + ch
      }
    }
  }

  funcao cadeia serializar_buffer_slides()
  {
    cadeia saida = "TEMA:" + sld_tema + "#"
    para (inteiro i = 0; i < sld_qtd; i++) {
      saida = saida + sld_titulos[i] + "|" + sld_l1[i] + "|" + sld_l2[i] + "|" + sld_l3[i] + "@"
    }
    retorne saida
  }

  funcao desenhar_slide(cadeia nome_arq, inteiro idx)
  {
    limpa()
    cadeia topo = "", meio = "", base = "", lat = "", bullet = "▸ "

    se (sld_tema == 1) {
      topo   = "╔══════════════════════════════════════════════════════════════╗\n"
      meio   = "╠══════════════════════════════════════════════════════════════╣\n"
      base   = "╚══════════════════════════════════════════════════════════════╝\n"
      lat    = "║ "
      bullet = "▸ "
    } senao se (sld_tema == 2) {
      topo   = "┌──────────────────────────────────────────────────────────────┐\n"
      meio   = "├──────────────────────────────────────────────────────────────┤\n"
      base   = "└──────────────────────────────────────────────────────────────┘\n"
      lat    = "│ "
      bullet = "• "
    } senao se (sld_tema == 3) {
      topo   = "/*============================================================*\\\n"
      meio   = "|>------------------------------------------------------------<|\n"
      base   = "\\*============================================================*/\n"
      lat    = ":: "
      bullet = ">> "
    } senao {
      topo   = "****************************************************************\n"
      meio   = "*--------------------------------------------------------------*\n"
      base   = "****************************************************************\n"
      lat    = "*  "
      bullet = "★ "
    }

    escreva("\n")
    escreva(topo)
    escreva(lat, "PORTUPOINT PRO | ", nome_arq, "  [Slide ", idx + 1, "/", sld_qtd, "]\n")
    escreva(meio)
    escreva(lat, "\n")
    escreva(lat, "   [ ", txt.caixa_alta(sld_titulos[idx]), " ]\n")
    escreva(lat, "\n")
    se (sld_l1[idx] != "") { escreva(lat, "   ", bullet, sld_l1[idx], "\n\n") }
    se (sld_l2[idx] != "") { escreva(lat, "   ", bullet, sld_l2[idx], "\n\n") }
    se (sld_l3[idx] != "") { escreva(lat, "   ", bullet, sld_l3[idx], "\n\n") }
    escreva(meio)
    escreva(lat, "Progresso: [")
    para (inteiro p = 0; p < sld_qtd; p++) {
      se (p <= idx) { escreva("██") } senao { escreva("░░") }
    }
    escreva("]   Autor: ", usuario_logado, "\n")
    escreva(base)
  }

  funcao editar_um_slide(inteiro idx)
  {
    cadeia t, a, b, c
    escreva("\n─── EDITANDO SLIDE ", idx + 1, " ───\n")
    escreva("(Digite '-' para deixar um tópico em branco)\n")
    escreva("Título do Slide: ") leia(t)
    escreva("Tópico / Linha 1: ") leia(a)
    escreva("Tópico / Linha 2: ") leia(b)
    escreva("Tópico / Linha 3: ") leia(c)

    se (a == "-") { a = "" }
    se (b == "-") { b = "" }
    se (c == "-") { c = "" }

    sld_titulos[idx] = limpar_separadores_slide(t)
    sld_l1[idx]      = limpar_separadores_slide(a)
    sld_l2[idx]      = limpar_separadores_slide(b)
    sld_l3[idx]      = limpar_separadores_slide(c)
  }

  funcao estudio_edicao_slides(inteiro id_arq)
  {
    carregar_slides_para_buffer(id_arq)
    inteiro op = 0

    enquanto (op != 7) {
      cabecalho("ESTÚDIO PORTUPOINT: " + nomes_arquivos[id_arq])
      cadeia nt = "Executivo"
      se (sld_tema == 2) { nt = "Minimalista" }
      senao se (sld_tema == 3) { nt = "Tech/Cyber" }
      senao se (sld_tema == 4) { nt = "Destaque" }

      escreva("  Tema Visual: ", nt, " | Total de Slides: ", sld_qtd, "/15\n\n")
      para (inteiro i = 0; i < sld_qtd; i++) {
        escreva("  [", i + 1, "] ", sld_titulos[i], "\n")
      }
      se (sld_qtd == 0) { escreva("  (Apresentação vazia)\n") }

      escreva("\n──────────────────────────────────────────────────────────────\n")
      escreva("  1. Editar um Slide      4. Trocar Ordem de Slides\n")
      escreva("  2. Adicionar Slide      5. Alterar Tema Visual\n")
      escreva("  3. Remover Slide        6. Pré-visualizar Agora\n")
      escreva("  7. Salvar e Sair do Estúdio\n")
      escreva("Escolha: ") leia(op)

      se (op == 1 e sld_qtd > 0) {
        inteiro num
        escreva("\nNúmero do slide para editar (1 a ", sld_qtd, "): ") leia(num)
        se (num >= 1 e num <= sld_qtd) {
          editar_um_slide(num - 1)
          escreva("[+] Slide atualizado!\n")
        } senao { escreva("[X] Slide inválido!\n") }
        pausa_ms(900)
      }
      senao se (op == 2) {
        se (sld_qtd < 15) {
          editar_um_slide(sld_qtd)
          sld_qtd++
          escreva("[+] Novo slide adicionado!\n")
        } senao { escreva("[X] Limite de 15 slides atingido!\n") }
        pausa_ms(900)
      }
      senao se (op == 3 e sld_qtd > 0) {
        inteiro num
        escreva("\nNúmero do slide para remover (1 a ", sld_qtd, "): ") leia(num)
        se (num >= 1 e num <= sld_qtd) {
          para (inteiro j = num - 1; j < sld_qtd - 1; j++) {
            sld_titulos[j] = sld_titulos[j+1]
            sld_l1[j]      = sld_l1[j+1]
            sld_l2[j]      = sld_l2[j+1]
            sld_l3[j]      = sld_l3[j+1]
          }
          sld_qtd--
          escreva("[+] Slide removido!\n")
        } senao { escreva("[X] Slide inválido!\n") }
        pausa_ms(900)
      }
      senao se (op == 4 e sld_qtd >= 2) {
        inteiro a, b
        escreva("\nTrocar slide nº: ") leia(a)
        escreva("Com slide nº: ") leia(b)
        se (a >= 1 e a <= sld_qtd e b >= 1 e b <= sld_qtd) {
          a-- b--
          cadeia tmp
          tmp = sld_titulos[a] sld_titulos[a] = sld_titulos[b] sld_titulos[b] = tmp
          tmp = sld_l1[a]      sld_l1[a]      = sld_l1[b]      sld_l1[b]      = tmp
          tmp = sld_l2[a]      sld_l2[a]      = sld_l2[b]      sld_l2[b]      = tmp
          tmp = sld_l3[a]      sld_l3[a]      = sld_l3[b]      sld_l3[b]      = tmp
          escreva("[+] Ordem alterada!\n")
        } senao { escreva("[X] Números inválidos!\n") }
        pausa_ms(900)
      }
      senao se (op == 5) {
        escreva("\nTemas: [1] Executivo  [2] Minimalista  [3] Tech/Cyber  [4] Destaque\nEscolha: ")
        inteiro nt_op leia(nt_op)
        se (nt_op >= 1 e nt_op <= 4) { sld_tema = nt_op escreva("[+] Tema alterado!\n") }
        pausa_ms(800)
      }
      senao se (op == 6 e sld_qtd > 0) {
        desenhar_slide(nomes_arquivos[id_arq], 0)
        pausar()
      }
      senao se (op == 7) {
        conteudos_arquivos[id_arq] = serializar_buffer_slides()
        escreva("\n[+] Alterações salvas em '", nomes_arquivos[id_arq], "'!\n")
        pausa_ms(1000)
      }
    }
  }

  funcao app_slides()
  {
    inteiro op_sld = 0
    enquanto (op_sld != 6)
    {
      cabecalho("PORTUPOINT PRO v3.0 - APRESENTAÇÕES (.SLD)")
      escreva("  1. Criar Nova Apresentação\n")
      escreva("  2. Editar Apresentação (Estúdio Completo)\n")
      escreva("  3. Modo Apresentação Interativo (Assistir)\n")
      escreva("  4. Criar a partir de Modelo Pronto (Templates)\n")
      escreva("  5. Excluir Apresentação\n")
      escreva("  6. Voltar\n")
      escreva("Escolha: ") leia(op_sld)

      se (op_sld == 1) {
        se (total_arquivos >= 40) { escreva("\n[X] Disco cheio!\n") pausa_ms(1200) }
        senao {
          cadeia nome_apres
          inteiro num_slides
          escreva("\nNome da apresentação (sem .sld): ") leia(nome_apres)
          escreva("Tema visual: [1] Executivo  [2] Minimalista  [3] Tech/Cyber  [4] Destaque: ")
          leia(sld_tema)
          se (sld_tema < 1 ou sld_tema > 4) { sld_tema = 1 }

          escreva("Quantos slides deseja criar agora? (1 a 15): ") leia(num_slides)
          se (num_slides < 1) { num_slides = 1 }
          se (num_slides > 15) { num_slides = 15 }

          sld_qtd = num_slides
          para (inteiro s = 0; s < sld_qtd; s++) {
            limpa()
            editar_um_slide(s)
          }

          nomes_arquivos[total_arquivos]     = nome_apres + ".sld"
          conteudos_arquivos[total_arquivos] = serializar_buffer_slides()
          donos_arquivos[total_arquivos]     = usuario_logado
          eh_zip[total_arquivos]             = falso
          senhas_arquivos[total_arquivos]    = ""
          total_arquivos++
          ganhar_xp(25)
          escreva("\n[+] Apresentação '", nome_apres, ".sld' salva! (+25 XP)\n")
          pausa_ms(1200)
        }
      }
      senao se (op_sld == 2 ou op_sld == 3 ou op_sld == 5) {
        cabecalho("MINHAS APRESENTAÇÕES (.SLD)")
        inteiro achou = 0
        para (inteiro i = 0; i < total_arquivos; i++) {
          se (donos_arquivos[i] == usuario_logado e txt.posicao_texto(".sld", nomes_arquivos[i], 0) != -1) {
            escreva(" [", i, "] - ", nomes_arquivos[i], "\n")
            achou++
          }
        }
        se (achou == 0) {
          escreva("  Nenhuma apresentação encontrada. Crie uma ou use um Modelo!\n")
          pausa_ms(1400)
        } senao {
          inteiro id_s
          escreva("\nDigite o ID (-1 cancelar): ") leia(id_s)
          se (id_s >= 0 e id_s < total_arquivos e donos_arquivos[id_s] == usuario_logado e txt.posicao_texto(".sld", nomes_arquivos[id_s], 0) != -1) {
            se (op_sld == 2) {
              estudio_edicao_slides(id_s)
            } senao se (op_sld == 3) {
              carregar_slides_para_buffer(id_s)
              se (sld_qtd == 0) { escreva("[X] Apresentação sem slides.\n") pausa_ms(1000) }
              senao {
                inteiro atual = 0
                cadeia nav = ""
                enquanto (nav != "S") {
                  desenhar_slide(nomes_arquivos[id_s], atual)
                  escreva("  [P] Próximo  [A] Anterior  [G] Ir p/ Slide  [T] Trocar Tema  [S] Sair\n")
                  escreva("  Comando > ") leia(nav)
                  nav = txt.caixa_alta(aparar(nav))

                  se (nav == "P" ou nav == "") {
                    se (atual < sld_qtd - 1) { atual++ }
                    senao { escreva("\n  [Fim da apresentação! Digite S para sair ou A para voltar]\n") pausa_ms(900) }
                  } senao se (nav == "A") {
                    se (atual > 0) { atual-- }
                  } senao se (nav == "G") {
                    inteiro dest
                    escreva("  Ir para qual slide (1 a ", sld_qtd, ")? ") leia(dest)
                    se (dest >= 1 e dest <= sld_qtd) { atual = dest - 1 }
                  } senao se (nav == "T") {
                    sld_tema++
                    se (sld_tema > 4) { sld_tema = 1 }
                  }
                }
              }
            } senao se (op_sld == 5) {
              remover_arquivo_por_id(id_s)
              escreva("\n[+] Apresentação excluída!\n")
              pausa_ms(1000)
            }
          }
        }
      }
      senao se (op_sld == 4) {
        se (total_arquivos >= 40) { escreva("\n[X] Disco cheio!\n") pausa_ms(1200) }
        senao {
          cabecalho("MODELOS PRONTOS (TEMPLATES)")
          escreva("  1. Trabalho Escolar (Estrutura Completa - 4 Slides)\n")
          escreva("  2. Projeto de TI / PortugOS (Tema Tech - 4 Slides)\n")
          escreva("  3. Cancelar\n")
          inteiro mod leia(mod)

          se (mod == 1) {
            sld_tema = 1 sld_qtd = 4
            sld_titulos[0] = "CAPA DO TRABALHO"        sld_l1[0] = "Tema: Tecnologia e Sociedade" sld_l2[0] = "Apresentado por: " + usuario_logado sld_l3[0] = "Feito no PortuPoint Pro"
            sld_titulos[1] = "1. INTRODUÇÃO"           sld_l1[1] = "Contextualização do problema principal" sld_l2[1] = "Por que esse assunto é importante hoje" sld_l3[1] = "Objetivos da pesquisa"
            sld_titulos[2] = "2. DESENVOLVIMENTO"      sld_l1[2] = "Principais descobertas e dados coletados" sld_l2[2] = "Exemplos práticos do dia a dia" sld_l3[2] = "Impacto positivo na educação"
            sld_titulos[3] = "3. CONCLUSÃO"            sld_l1[3] = "Resumo dos resultados obtidos" sld_l2[3] = "Perspectivas para o futuro" sld_l3[3] = "Obrigado pela atenção! Dúvidas?"
            nomes_arquivos[total_arquivos]     = "trabalho_escolar.sld"
            conteudos_arquivos[total_arquivos] = serializar_buffer_slides()
            donos_arquivos[total_arquivos]     = usuario_logado
            eh_zip[total_arquivos]             = falso
            senhas_arquivos[total_arquivos]    = ""
            total_arquivos++
            escreva("\n[+] Modelo 'trabalho_escolar.sld' criado! Você já pode assistir ou editar.\n")
            pausa_ms(1400)
          } senao se (mod == 2) {
            sld_tema = 3 sld_qtd = 4
            sld_titulos[0] = "ARQUITETURA PORTUGOS 4.0" sld_l1[0] = "Sistema Operacional Educacional em Portugol" sld_l2[0] = "Foco em produtividade, lógica e programação" sld_l3[0] = "Desenvolvedor: " + usuario_logado
            sld_titulos[1] = "VISUAL SHIDO CODES v2.0"  sld_l1[1] = "Editor de código linha a linha com Linter" sld_l2[1] = "Interpretador real de variáveis e condicionais" sld_l3[1] = "Inspetor de memória integrado (Debugger)"
            sld_titulos[2] = "ECOSSISTEMA DE APPS"      sld_l1[2] = "PortuPoint Pro, Bloco de Notas e PortuZIP" sld_l2[2] = "PortuMail interno, Tarefas e Calendário" sld_l3[2] = "Calculadora com Bhaskara e Gráficos ASCII"
            sld_titulos[3] = "PRÓXIMOS PASSOS"          sld_l1[3] = "Expandir comandos do compilador Shido" sld_l2[3] = "Criar novos desafios no Fliperama" sld_l3[3] = "Fim da apresentação!"
            nomes_arquivos[total_arquivos]     = "projeto_ti.sld"
            conteudos_arquivos[total_arquivos] = serializar_buffer_slides()
            donos_arquivos[total_arquivos]     = usuario_logado
            eh_zip[total_arquivos]             = falso
            senhas_arquivos[total_arquivos]    = ""
            total_arquivos++
            escreva("\n[+] Modelo 'projeto_ti.sld' criado!\n")
            pausa_ms(1400)
          }
        }
      }
    }
  }

  // =========================================================================
  //              VISUAL SHIDO CODES v2.0 (IDE + INTERPRETADOR REAL)
  // =========================================================================

  funcao inteiro vsc_buscar_var(cadeia nome)
  {
    nome = aparar(nome)
    para (inteiro i = 0; i < vsc_total_vars; i++) {
      se (vsc_var_nomes[i] == nome) { retorne i }
    }
    retorne -1
  }

  funcao vsc_definir_var(cadeia nome, cadeia tipo, cadeia valor)
  {
    nome = aparar(nome)
    inteiro idx = vsc_buscar_var(nome)
    se (idx != -1) {
      vsc_var_valores[idx] = valor
      se (tipo != "") { vsc_var_tipos[idx] = tipo }
    } senao se (vsc_total_vars < 50) {
      vsc_var_nomes[vsc_total_vars]   = nome
      vsc_var_tipos[vsc_total_vars]   = tipo
      vsc_var_valores[vsc_total_vars] = valor
      vsc_total_vars++
    }
  }

  funcao inteiro vsc_achar_operador(cadeia expr, cadeia op)
  {
    inteiro tam = txt.numero_caracteres(expr)
    logico dentro_aspas = falso
    para (inteiro i = 0; i < tam; i++) {
      cadeia c = txt.extrair_subtexto(expr, i, i + 1)
      se (c == "\"") { dentro_aspas = nao dentro_aspas }
      senao se (nao dentro_aspas e c == op) {
        se (op == "-" e i == 0) {
          // ignora sinal negativo no começo
        } senao {
          retorne i
        }
      }
    }
    retorne -1
  }

  funcao cadeia vsc_avaliar_expr(cadeia expr)
  {
    expr = aparar(expr)
    inteiro tam = txt.numero_caracteres(expr)
    se (tam == 0) { retorne "" }

    // Literal entre aspas (se não houver operador fora das aspas)
    se (tam >= 2 e txt.extrair_subtexto(expr, 0, 1) == "\"" e txt.extrair_subtexto(expr, tam - 1, tam) == "\"") {
      se (vsc_achar_operador(expr, "+") == -1) {
        cadeia dentro = txt.extrair_subtexto(expr, 1, tam - 1)
        retorne txt.substituir(dentro, "\\n", "\n")
      }
    }

    // Precedência baixa primeiro: + e -
    inteiro pos_op = vsc_achar_operador(expr, "+")
    cadeia op_usado = "+"
    se (pos_op == -1) { pos_op = vsc_achar_operador(expr, "-") op_usado = "-" }
    se (pos_op == -1) { pos_op = vsc_achar_operador(expr, "*") op_usado = "*" }
    se (pos_op == -1) { pos_op = vsc_achar_operador(expr, "/") op_usado = "/" }

    se (pos_op != -1) {
      cadeia esq = vsc_avaliar_expr(txt.extrair_subtexto(expr, 0, pos_op))
      cadeia dir = vsc_avaliar_expr(txt.extrair_subtexto(expr, pos_op + 1, tam))

      se (eh_numero(esq) e eh_numero(dir)) {
        real n1 = texto_para_real(esq)
        real n2 = texto_para_real(dir)
        real r = 0.0
        se (op_usado == "+") { r = n1 + n2 }
        senao se (op_usado == "-") { r = n1 - n2 }
        senao se (op_usado == "*") { r = n1 * n2 }
        senao se (op_usado == "/") {
          se (n2 == 0.0) { retorne "ERRO_DIV_ZERO" }
          r = n1 / n2
        }
        se (r == mat.arredondar(r, 0)) {
          inteiro ri = mat.arredondar(r, 0)
          retorne "" + ri
        }
        retorne "" + mat.arredondar(r, 4)
      } senao se (op_usado == "+") {
        retorne esq + dir
      }
    }

    // Verifica se é uma variável conhecida
    inteiro idx = vsc_buscar_var(expr)
    se (idx != -1) { retorne vsc_var_valores[idx] }

    retorne expr
  }

  funcao logico vsc_avaliar_condicao(cadeia cond)
  {
    cond = aparar(cond)
    cadeia ops[6] = {"==", "!=", ">=", "<=", ">", "<"}
    para (inteiro k = 0; k < 6; k++) {
      inteiro p = txt.posicao_texto(ops[k], cond, 0)
      se (p != -1) {
        inteiro tam_op = txt.numero_caracteres(ops[k])
        cadeia esq = vsc_avaliar_expr(txt.extrair_subtexto(cond, 0, p))
        cadeia dir = vsc_avaliar_expr(txt.extrair_subtexto(cond, p + tam_op, txt.numero_caracteres(cond)))

        se (eh_numero(esq) e eh_numero(dir)) {
          real a = texto_para_real(esq)
          real b = texto_para_real(dir)
          se (ops[k] == "==") { retorne a == b }
          se (ops[k] == "!=") { retorne a != b }
          se (ops[k] == ">=") { retorne a >= b }
          se (ops[k] == "<=") { retorne a <= b }
          se (ops[k] == ">")  { retorne a > b }
          se (ops[k] == "<")  { retorne a < b }
        } senao {
          se (ops[k] == "==") { retorne esq == dir }
          se (ops[k] == "!=") { retorne esq != dir }
          retorne falso
        }
      }
    }
    retorne (txt.caixa_baixa(vsc_avaliar_expr(cond)) == "verdadeiro")
  }

  funcao vsc_executar_escreva(cadeia argumentos)
  {
    inteiro tam = txt.numero_caracteres(argumentos)
    logico dentro_aspas = falso
    cadeia atual = ""

    para (inteiro i = 0; i < tam; i++) {
      cadeia c = txt.extrair_subtexto(argumentos, i, i + 1)
      se (c == "\"") {
        dentro_aspas = nao dentro_aspas
        atual = atual + c
      } senao se (c == "," e nao dentro_aspas) {
        escreva(vsc_avaliar_expr(atual))
        atual = ""
      } senao {
        atual = atual + c
      }
    }
    se (aparar(atual) != "") {
      escreva(vsc_avaliar_expr(atual))
    }
    escreva("\n")
  }

  funcao vsc_compilar_e_rodar(inteiro id_exec, logico mostrar_debug)
  {
    limpa()
    escreva("Compilando e analisando ", nomes_arquivos[id_exec], "...\n")
    pausa_ms(700)

    cadeia cod = conteudos_arquivos[id_exec]
    inteiro tam_cod = txt.numero_caracteres(cod)

    // Quebra em linhas e analisa chaves
    cadeia linhas[120]
    inteiro qtd_linhas = 0
    cadeia buf = ""
    inteiro abre_ch = 0, fecha_ch = 0

    para (inteiro i = 0; i < tam_cod; i++) {
      cadeia ch = txt.extrair_subtexto(cod, i, i + 1)
      se (ch == "{") { abre_ch++ }
      senao se (ch == "}") { fecha_ch++ }

      se (ch == "\n") {
        se (qtd_linhas < 120) {
          linhas[qtd_linhas] = buf
          qtd_linhas++
        }
        buf = ""
      } senao {
        buf = buf + ch
      }
    }
    se (buf != "" e qtd_linhas < 120) {
      linhas[qtd_linhas] = buf
      qtd_linhas++
    }

    logico tem_programa = (txt.posicao_texto("programa", cod, 0) != -1)
    logico tem_inicio   = (txt.posicao_texto("inicio", cod, 0) != -1)

    se (nao tem_programa ou nao tem_inicio) {
      escreva("\n[ERRO DE COMPILAÇÃO] Estrutura 'programa' ou 'funcao inicio()' ausente.\n")
      pausar()
      retorne
    }
    se (abre_ch != fecha_ch ou abre_ch == 0) {
      escreva("\n[ERRO DE SINTAXE] Chaves desbalanceadas! '{' = ", abre_ch, " | '}' = ", fecha_ch, "\n")
      pausar()
      retorne
    }

    escreva("[ OK ] Compilação concluída (0 erros | ", qtd_linhas, " linhas).\n")
    pausa_ms(500)
    escreva("\n╔═══════════════ TERMINAL VIRTUAL SHIDO ═══════════════╗\n")

    // Reinicia memória do runtime
    vsc_total_vars = 0
    logico pular_bloco = falso
    logico aguardando_abre = falso
    inteiro nivel_pulo = 0
    logico ultimo_se_ok = falso

    para (inteiro i = 0; i < qtd_linhas; i++) {
      cadeia ln = aparar(linhas[i])

      se (pular_bloco) {
        se (txt.posicao_texto("{", ln, 0) != -1) {
          nivel_pulo++
          aguardando_abre = falso
        }
        se (txt.posicao_texto("}", ln, 0) != -1) {
          nivel_pulo--
          se (nivel_pulo <= 0 e nao aguardando_abre) {
            pular_bloco = falso
          }
        }
      } senao se (ln != "" e txt.posicao_texto("//", ln, 0) != 0) {
        // Ignora cabeçalhos estruturais puros
        se (ln == "programa" ou ln == "programa {" ou ln == "{" ou ln == "}" ou txt.posicao_texto("funcao inicio", ln, 0) == 0) {
          // estrutura ok
        }
        // --- SENAO ---
        senao se (txt.posicao_texto("senao", ln, 0) == 0) {
          se (ultimo_se_ok) {
            se (txt.posicao_texto("{", ln, 0) != -1 e txt.posicao_texto("}", ln, 0) != -1) {
              // bloco em uma linha apenas ignorado
            } senao se (txt.posicao_texto("{", ln, 0) != -1) {
              pular_bloco = verdadeiro
              aguardando_abre = falso
              nivel_pulo = 1
            } senao {
              pular_bloco = verdadeiro
              aguardando_abre = verdadeiro
              nivel_pulo = 0
            }
          }
        }
        // --- SE (...) ---
        senao se (txt.posicao_texto("se (", ln, 0) == 0 ou txt.posicao_texto("se(", ln, 0) == 0) {
          inteiro p1 = txt.posicao_texto("(", ln, 0)
          inteiro p2 = txt.posicao_texto(")", ln, p1 + 1)
          se (p1 != -1 e p2 != -1) {
            cadeia cond = txt.extrair_subtexto(ln, p1 + 1, p2)
            ultimo_se_ok = vsc_avaliar_condicao(cond)
            se (nao ultimo_se_ok) {
              se (txt.posicao_texto("{", ln, p2) != -1 e txt.posicao_texto("}", ln, p2) != -1) {
                // bloco inline falso ignorado
              } senao se (txt.posicao_texto("{", ln, p2) != -1) {
                pular_bloco = verdadeiro
                aguardando_abre = falso
                nivel_pulo = 1
              } senao {
                pular_bloco = verdadeiro
                aguardando_abre = verdadeiro
                nivel_pulo = 0
              }
            }
          }
        }
        // --- DECLARAÇÃO DE VARIÁVEIS ---
        senao se (txt.posicao_texto("inteiro ", ln, 0) == 0 ou txt.posicao_texto("real ", ln, 0) == 0 ou txt.posicao_texto("cadeia ", ln, 0) == 0 ou txt.posicao_texto("logico ", ln, 0) == 0) {
          inteiro p_esp = txt.posicao_texto(" ", ln, 0)
          cadeia tipo_v = txt.extrair_subtexto(ln, 0, p_esp)
          cadeia resto  = aparar(txt.extrair_subtexto(ln, p_esp + 1, txt.numero_caracteres(ln)))
          inteiro p_eq  = txt.posicao_texto("=", resto, 0)

          se (p_eq != -1) {
            cadeia nome_v = aparar(txt.extrair_subtexto(resto, 0, p_eq))
            cadeia expr_v = aparar(txt.extrair_subtexto(resto, p_eq + 1, txt.numero_caracteres(resto)))
            vsc_definir_var(nome_v, tipo_v, vsc_avaliar_expr(expr_v))
          } senao {
            cadeia padrao = ""
            se (tipo_v == "inteiro" ou tipo_v == "real") { padrao = "0" }
            senao se (tipo_v == "logico") { padrao = "falso" }
            vsc_definir_var(resto, tipo_v, padrao)
          }
        }
        // --- ESCREVA(...) ---
        senao se (txt.posicao_texto("escreva(", ln, 0) == 0 ou txt.posicao_texto("escreva (", ln, 0) == 0) {
          inteiro p1 = txt.posicao_texto("(", ln, 0)
          inteiro tam_ln = txt.numero_caracteres(ln)
          inteiro p2 = tam_ln - 1
          enquanto (p2 > p1 e txt.extrair_subtexto(ln, p2, p2 + 1) != ")") { p2-- }
          se (p2 > p1) {
            vsc_executar_escreva(txt.extrair_subtexto(ln, p1 + 1, p2))
          }
        }
        // --- LEIA(...) ---
        senao se (txt.posicao_texto("leia(", ln, 0) == 0 ou txt.posicao_texto("leia (", ln, 0) == 0) {
          inteiro p1 = txt.posicao_texto("(", ln, 0)
          inteiro p2 = txt.posicao_texto(")", ln, p1 + 1)
          se (p1 != -1 e p2 != -1) {
            cadeia nome_v = aparar(txt.extrair_subtexto(ln, p1 + 1, p2))
            cadeia entrada
            escreva("  [entrada ", nome_v, "] > ")
            leia(entrada)
            inteiro idx_v = vsc_buscar_var(nome_v)
            se (idx_v != -1) { vsc_var_valores[idx_v] = entrada }
            senao { vsc_definir_var(nome_v, "cadeia", entrada) }
          }
        }
        // --- LIMPA() ---
        senao se (txt.posicao_texto("limpa()", ln, 0) == 0) {
          limpa()
          escreva("╔═══════════════ TERMINAL VIRTUAL SHIDO ═══════════════╗\n")
        }
        // --- AGUARDE(...) ---
        senao se (txt.posicao_texto("aguarde(", ln, 0) == 0) {
          inteiro p1 = txt.posicao_texto("(", ln, 0)
          inteiro p2 = txt.posicao_texto(")", ln, p1 + 1)
          se (p1 != -1 e p2 != -1) {
            cadeia ms_txt = vsc_avaliar_expr(txt.extrair_subtexto(ln, p1 + 1, p2))
            se (eh_numero(ms_txt)) {
              inteiro ms_val = mat.arredondar(texto_para_real(ms_txt), 0)
              se (ms_val > 5000) { ms_val = 5000 }
              se (ms_val > 0) { u.aguarde(ms_val) }
            }
          }
        }
        // --- ATRIBUIÇÃO (var = expr) ---
        senao se (txt.posicao_texto("=", ln, 0) != -1) {
          inteiro p_eq = txt.posicao_texto("=", ln, 0)
          cadeia nome_v = aparar(txt.extrair_subtexto(ln, 0, p_eq))
          cadeia expr_v = aparar(txt.extrair_subtexto(ln, p_eq + 1, txt.numero_caracteres(ln)))
          vsc_definir_var(nome_v, "", vsc_avaliar_expr(expr_v))
        }
      }
    }

    escreva("╚══════════════════════════════════════════════════════╝\n")
    ganhar_xp(20)
    escreva("  [Execução finalizada com sucesso! +20 XP]\n")

    se (mostrar_debug) {
      escreva("\n─── INSPETOR DE MEMÓRIA (DEBUGGER) ───\n")
      se (vsc_total_vars == 0) {
        escreva("  (Nenhuma variável alocada na memória)\n")
      } senao {
        para (inteiro v = 0; v < vsc_total_vars; v++) {
          escreva("  • [", vsc_var_tipos[v], "] ", vsc_var_nomes[v], " = \"", vsc_var_valores[v], "\"\n")
        }
      }
    }
    pausar()
  }

  funcao vsc_editar_codigo_existente(inteiro id_arq)
  {
    cadeia linhas[120]
    inteiro qtd = 0
    cadeia cod = conteudos_arquivos[id_arq]
    inteiro tam = txt.numero_caracteres(cod)
    cadeia buf = ""

    para (inteiro i = 0; i < tam; i++) {
      cadeia c = txt.extrair_subtexto(cod, i, i + 1)
      se (c == "\n") {
        se (qtd < 120) { linhas[qtd] = buf qtd++ }
        buf = ""
      } senao { buf = buf + c }
    }
    se (buf != "" e qtd < 120) { linhas[qtd] = buf qtd++ }

    inteiro op = 0
    enquanto (op != 5) {
      cabecalho("EDITOR SHIDO: " + nomes_arquivos[id_arq])
      para (inteiro i = 0; i < qtd; i++) {
        se (i + 1 < 10) { escreva("  ", i + 1, " │ ", linhas[i], "\n") }
        senao { escreva(" ", i + 1, " │ ", linhas[i], "\n") }
      }
      escreva("──────────────────────────────────────────────────────────────\n")
      escreva("  1. Alterar Linha   2. Inserir Linha   3. Apagar Linha   4. Salvar e Rodar   5. Salvar e Sair\n")
      escreva("Escolha: ") leia(op)

      se (op == 1 e qtd > 0) {
        inteiro nl
        cadeia nova_ln
        escreva("Número da linha (1 a ", qtd, "): ") leia(nl)
        se (nl >= 1 e nl <= qtd) {
          escreva("Novo conteúdo da linha ", nl, ":\n > ") leia(nova_ln)
          linhas[nl - 1] = nova_ln
        }
      }
      senao se (op == 2 e qtd < 120) {
        inteiro pos
        cadeia nova_ln
        escreva("Inserir em qual posição? (1 a ", qtd + 1, "): ") leia(pos)
        se (pos >= 1 e pos <= qtd + 1) {
          escreva("Conteúdo da nova linha:\n > ") leia(nova_ln)
          para (inteiro j = qtd; j >= pos; j--) { linhas[j] = linhas[j - 1] }
          linhas[pos - 1] = nova_ln
          qtd++
        }
      }
      senao se (op == 3 e qtd > 0) {
        inteiro nl
        escreva("Número da linha para apagar (1 a ", qtd, "): ") leia(nl)
        se (nl >= 1 e nl <= qtd) {
          para (inteiro j = nl - 1; j < qtd - 1; j++) { linhas[j] = linhas[j + 1] }
          qtd--
        }
      }
      senao se (op == 4 ou op == 5) {
        cadeia novo_cod = ""
        para (inteiro i = 0; i < qtd; i++) { novo_cod = novo_cod + linhas[i] + "\n" }
        conteudos_arquivos[id_arq] = novo_cod
        escreva("\n[+] Código salvo!\n")
        pausa_ms(700)
        se (op == 4) { vsc_compilar_e_rodar(id_arq, verdadeiro) }
      }
    }
  }

  funcao vsc_analisar_codigo(inteiro id_arq)
  {
    cabecalho("VISUALIZAR & LINTER: " + nomes_arquivos[id_arq])
    cadeia cod = conteudos_arquivos[id_arq]
    inteiro tam = txt.numero_caracteres(cod)
    inteiro num_lin = 1, abre = 0, fecha = 0, escrevas = 0, leias = 0
    cadeia buf = ""

    para (inteiro i = 0; i < tam; i++) {
      cadeia c = txt.extrair_subtexto(cod, i, i + 1)
      se (c == "{") { abre++ }
      senao se (c == "}") { fecha++ }
      se (c == "\n") {
        se (num_lin < 10) { escreva("  ", num_lin, " │ ", buf, "\n") }
        senao { escreva(" ", num_lin, " │ ", buf, "\n") }
        se (txt.posicao_texto("escreva", buf, 0) != -1) { escrevas++ }
        se (txt.posicao_texto("leia", buf, 0) != -1) { leias++ }
        num_lin++
        buf = ""
      } senao { buf = buf + c }
    }

    escreva("\n─── RELATÓRIO DO LINTER ───\n")
    escreva("  Linhas: ", num_lin - 1, " | Comandos escreva: ", escrevas, " | Comandos leia: ", leias, "\n")
    escreva("  Chaves '{': ", abre, " | '}': ", fecha)
    se (abre == fecha e abre > 0) { escreva("  [OK]\n") }
    senao { escreva("  [ALERTA: Chaves desbalanceadas!]\n") }
    pausar()
  }

  funcao app_visual_shido_codes()
  {
    inteiro op_ide = 0
    enquanto (op_ide != 8)
    {
      cabecalho("VISUAL SHIDO CODES v2.0 (IDE + INTERPRETADOR)")
      escreva("  1. Criar Novo Código (.por)\n")
      escreva("  2. Editar Código Existente (Por Linha)\n")
      escreva("  3. Visualizar Código + Linter (Estatísticas)\n")
      escreva("  4. Compilar e Executar Programa\n")
      escreva("  5. Executar em Modo Debug (Com Inspetor de Memória)\n")
      escreva("  6. Criar Programa a partir de Modelos (Templates)\n")
      escreva("  7. Excluir Código (.por)\n")
      escreva("  8. Fechar Visual Shido Codes\n")
      escreva("Escolha: ") leia(op_ide)

      se (op_ide == 1) {
        se (total_arquivos >= 40) { escreva("\n[X] Disco cheio!\n") pausa_ms(1200) }
        senao {
          cadeia nome_arq, linha = ""
          cadeia linhas_novas[120]
          inteiro qtd = 0

          escreva("\nNome do programa (sem .por): ") leia(nome_arq)
          limpa()
          escreva("─── NOVO CÓDIGO: ", nome_arq, ".por ───\n")
          escreva("Comandos suportados no Runtime:\n")
          escreva("  inteiro/real/cadeia x = valor | escreva(\"txt\", x) | leia(x)\n")
          escreva("  x = a + b (-, *, /) | se (x > 10) { ... } senao { ... } | limpa() | aguarde(ms)\n")
          escreva("Digite 'DESFAZER' para apagar a última linha ou 'FIM' para salvar.\n\n")

          enquanto (linha != "FIM" e qtd < 120) {
            escreva(" ", qtd + 1, " │ ")
            leia(linha)
            se (linha == "DESFAZER") {
              se (qtd > 0) { qtd-- escreva("   [Última linha removida]\n") }
            } senao se (linha != "FIM") {
              linhas_novas[qtd] = linha
              qtd++
            }
          }

          cadeia codigo_final = ""
          para (inteiro i = 0; i < qtd; i++) { codigo_final = codigo_final + linhas_novas[i] + "\n" }

          nomes_arquivos[total_arquivos]     = nome_arq + ".por"
          conteudos_arquivos[total_arquivos] = codigo_final
          donos_arquivos[total_arquivos]     = usuario_logado
          eh_zip[total_arquivos]             = falso
          senhas_arquivos[total_arquivos]    = ""
          total_arquivos++
          ganhar_xp(30)
          escreva("\n[+] Código '", nome_arq, ".por' salvo! (+30 XP)\n")
          pausa_ms(1200)
        }
      }
      senao se (op_ide == 2 ou op_ide == 3 ou op_ide == 4 ou op_ide == 5 ou op_ide == 7) {
        cabecalho("MEUS CÓDIGOS FONTE (.POR)")
        inteiro encontrados = 0
        para (inteiro i = 0; i < total_arquivos; i++) {
          se (donos_arquivos[i] == usuario_logado e txt.posicao_texto(".por", nomes_arquivos[i], 0) != -1) {
            escreva(" [", i, "] - ", nomes_arquivos[i], "\n")
            encontrados++
          }
        }
        se (encontrados == 0) {
          escreva("  Nenhum código encontrado. Crie um ou carregue um Modelo na opção [6]!\n")
          pausa_ms(1500)
        } senao {
          inteiro id_c
          escreva("\nDigite o ID (-1 cancelar): ") leia(id_c)
          se (id_c >= 0 e id_c < total_arquivos e donos_arquivos[id_c] == usuario_logado e txt.posicao_texto(".por", nomes_arquivos[id_c], 0) != -1) {
            se (op_ide == 2) { vsc_editar_codigo_existente(id_c) }
            senao se (op_ide == 3) { vsc_analisar_codigo(id_c) }
            senao se (op_ide == 4) { vsc_compilar_e_rodar(id_c, falso) }
            senao se (op_ide == 5) { vsc_compilar_e_rodar(id_c, verdadeiro) }
            senao se (op_ide == 7) {
              remover_arquivo_por_id(id_c)
              escreva("\n[+] Código excluído!\n")
              pausa_ms(1000)
            }
          }
        }
      }
      senao se (op_ide == 6) {
        se (total_arquivos >= 40) { escreva("\n[X] Disco cheio!\n") pausa_ms(1200) }
        senao {
          cabecalho("MODELOS DE CÓDIGO SHIDO (.POR)")
          escreva("  1. Saudação Interativa (leia + escreva + variáveis)\n")
          escreva("  2. Somador Inteligente (leia dois números + cálculos)\n")
          escreva("  3. Verificador de Aprovação (se / senao com média)\n")
          escreva("  4. Cancelar\n")
          inteiro m leia(m)

          cadeia n_mod = "", c_mod = ""
          se (m == 1) {
            n_mod = "saudacao.por"
            c_mod = "programa {\n  funcao inicio() {\n    cadeia nome\n    escreva(\"Qual é o seu nome?\")\n    leia(nome)\n    escreva(\"Bem-vindo ao Shido Runtime, \", nome, \"!\")\n  }\n}\n"
          } senao se (m == 2) {
            n_mod = "somador.por"
            c_mod = "programa {\n  funcao inicio() {\n    real a\n    real b\n    escreva(\"Digite o primeiro número:\")\n    leia(a)\n    escreva(\"Digite o segundo número:\")\n    leia(b)\n    real soma = a + b\n    real mult = a * b\n    escreva(\"Soma = \", soma)\n    escreva(\"Multiplicação = \", mult)\n  }\n}\n"
          } senao se (m == 3) {
            n_mod = "media_escolar.por"
            c_mod = "programa {\n  funcao inicio() {\n    real n1\n    real n2\n    escreva(\"Digite a 1ª nota:\")\n    leia(n1)\n    escreva(\"Digite a 2ª nota:\")\n    leia(n2)\n    real soma = n1 + n2\n    real media = soma / 2\n    escreva(\"Média final: \", media)\n    se (media >= 7) {\n      escreva(\"Status: APROVADO!\")\n    }\n    senao {\n      escreva(\"Status: RECUPERAÇÃO!\")\n    }\n  }\n}\n"
          }

          se (n_mod != "") {
            nomes_arquivos[total_arquivos]     = n_mod
            conteudos_arquivos[total_arquivos] = c_mod
            donos_arquivos[total_arquivos]     = usuario_logado
            eh_zip[total_arquivos]             = falso
            senhas_arquivos[total_arquivos]    = ""
            total_arquivos++
            escreva("\n[+] Modelo '", n_mod, "' salvo! Use a opção [4] ou [5] para executar.\n")
            pausa_ms(1400)
          }
        }
      }
    }
  }

  // =========================================================================
  //                    DEMAIS APLICATIVOS DO SISTEMA
  // =========================================================================

  funcao app_monitor_sistema()
  {
    cabecalho("MONITOR DE RECURSOS DO SISTEMA")
    inteiro id = obter_indice_usuario(usuario_logado)
    inteiro uptime = (u.tempo_decorrido() - tempo_boot) / 1000
    inteiro perc_disco = (total_arquivos * 100) / 40
    inteiro minhas_t = 0, feitas_t = 0
    para (inteiro i = 0; i < total_tarefas; i++) {
      se (tarefas_dono[i] == usuario_logado) {
        minhas_t++
        se (tarefas_feita[i]) { feitas_t++ }
      }
    }

    escreva("  Tempo Ligado:   ", uptime, " segundos\n")
    escreva("  Usuários:       ", total_usuarios, "/10 contas\n")
    escreva("  Disco Virtual:  [")
    inteiro blocos = total_arquivos / 2
    para (inteiro b = 0; b < 20; b++) {
      se (b < blocos) { escreva("█") } senao { escreva("░") }
    }
    escreva("] ", perc_disco, "% (", total_arquivos, "/40)\n")
    escreva("  E-mails Salvos: ", total_mails, "/30\n")
    escreva("  Contatos:       ", total_contatos, "/20\n")
    escreva("  Lembretes:      ", total_lembretes, "/20\n")
    escreva("  Suas Tarefas:   ", feitas_t, " concluída(s) de ", minhas_t, "\n")
    escreva("  Seu Progresso:  ", obter_patente(xp_usuarios[id]), " (", xp_usuarios[id], " XP)\n")
    pausar()
  }

  funcao app_conversor_e_cronometro()
  {
    inteiro op = 0
    real valor

    enquanto (op != 7) {
      cabecalho("CONVERSOR CIENTÍFICO & CRONÔMETRO")
      escreva("  1. Temperatura (°C -> °F e K)\n")
      escreva("  2. Dados Digitais (MB -> KB e GB)\n")
      escreva("  3. Comprimento (Metros -> cm e km)\n")
      escreva("  4. Massa / Peso (kg -> g e libras)\n")
      escreva("  5. Velocidade (km/h -> m/s e mph)\n")
      escreva("  6. Cronômetro Digital (com Voltas / Laps)\n")
      escreva("  7. Voltar\n")
      escreva("Escolha: ") leia(op)

      se (op == 1) {
        escreva("\nCelsius (°C): ") leia(valor)
        escreva("  -> Fahrenheit: ", mat.arredondar((valor * 1.8) + 32.0, 2), " °F\n")
        escreva("  -> Kelvin:     ", mat.arredondar(valor + 273.15, 2), " K\n")
        pausar()
      } senao se (op == 2) {
        escreva("\nMegabytes (MB): ") leia(valor)
        escreva("  -> Kilobytes: ", mat.arredondar(valor * 1024.0, 2), " KB\n")
        escreva("  -> Gigabytes: ", mat.arredondar(valor / 1024.0, 4), " GB\n")
        pausar()
      } senao se (op == 3) {
        escreva("\nMetros (m): ") leia(valor)
        escreva("  -> Centímetros: ", mat.arredondar(valor * 100.0, 2), " cm\n")
        escreva("  -> Quilômetros: ", mat.arredondar(valor / 1000.0, 4), " km\n")
        pausar()
      } senao se (op == 4) {
        escreva("\nQuilogramas (kg): ") leia(valor)
        escreva("  -> Gramas: ", mat.arredondar(valor * 1000.0, 2), " g\n")
        escreva("  -> Libras: ", mat.arredondar(valor * 2.20462, 2), " lb\n")
        pausar()
      } senao se (op == 5) {
        escreva("\nVelocidade (km/h): ") leia(valor)
        escreva("  -> Metros/seg: ", mat.arredondar(valor / 3.6, 2), " m/s\n")
        escreva("  -> Milhas/h:   ", mat.arredondar(valor * 0.621371, 2), " mph\n")
        pausar()
      } senao se (op == 6) {
        app_cronometro()
      }
    }
  }

  funcao app_cronometro()
  {
    cadeia cmd = ""
    cabecalho("CRONÔMETRO DIGITAL COM VOLTAS")
    escreva("Pressione ENTER para INICIAR: ") leia(cmd)
    inteiro inicio_t = u.tempo_decorrido()
    inteiro volta = 1

    enquanto (txt.caixa_alta(cmd) != "P") {
      escreva("\n[●] Rodando... Digite 'V' para marcar volta ou 'P' para PARAR: ")
      leia(cmd)
      real decorrido = (u.tempo_decorrido() - inicio_t) / 1000.0
      se (txt.caixa_alta(cmd) == "V") {
        escreva("  -> Volta #", volta, ": ", mat.arredondar(decorrido, 3), "s\n")
        volta++
      } senao se (txt.caixa_alta(cmd) == "P") {
        escreva("\n  >> TEMPO FINAL: ", mat.arredondar(decorrido, 3), " segundos.\n")
      }
    }
    pausar()
  }

  funcao registrar_hist_calc(cadeia item)
  {
    se (calc_total_hist < 10) {
      calc_historico[calc_total_hist] = item
      calc_total_hist++
    } senao {
      para (inteiro i = 0; i < 9; i++) { calc_historico[i] = calc_historico[i + 1] }
      calc_historico[9] = item
    }
  }

  funcao app_calculadora()
  {
    inteiro op = 0
    real n1, n2, res

    enquanto (op != 16) {
      cabecalho("CALCULADORA CIENTÍFICA + BHASKARA")
      escreva("  1. Somar            9. Menor Número\n")
      escreva("  2. Subtrair        10. Logaritmo\n")
      escreva("  3. Multiplicar     11. Arredondar\n")
      escreva("  4. Dividir         12. Valor Absoluto\n")
      escreva("  5. Potência        13. Fatorial\n")
      escreva("  6. Raiz Quadrada   14. Equação 2º Grau (Bhaskara)\n")
      escreva("  7. Porcentagem     15. Ver Histórico (", calc_total_hist, "/10)\n")
      escreva("  8. Maior Número    16. Voltar\n")
      escreva("Escolha: ") leia(op)

      se (op >= 1 e op <= 13) {
        se (op == 6 ou op == 11 ou op == 12 ou op == 13) {
          escreva("Número: ") leia(n1) n2 = 0.0
        } senao se (op == 7) {
          escreva("Porcentagem (%): ") leia(n1)
          escreva("Valor total: ") leia(n2)
        } senao se (op == 10) {
          escreva("Logaritmando: ") leia(n1)
          escreva("Base: ") leia(n2)
        } senao {
          escreva("1º número: ") leia(n1)
          escreva("2º número: ") leia(n2)
        }

        escolha (op) {
          caso 1: res = n1 + n2 escreva("\n=> ", n1, " + ", n2, " = ", res, "\n") registrar_hist_calc(n1 + " + " + n2 + " = " + res) pare
          caso 2: res = n1 - n2 escreva("\n=> ", n1, " - ", n2, " = ", res, "\n") registrar_hist_calc(n1 + " - " + n2 + " = " + res) pare
          caso 3: res = n1 * n2 escreva("\n=> ", n1, " * ", n2, " = ", res, "\n") registrar_hist_calc(n1 + " * " + n2 + " = " + res) pare
          caso 4:
            se (n2 == 0) { escreva("\n[ERRO] Divisão por zero!\n") }
            senao { res = n1 / n2 escreva("\n=> ", n1, " / ", n2, " = ", res, "\n") registrar_hist_calc(n1 + " / " + n2 + " = " + res) } pare
          caso 5: res = mat.potencia(n1, n2) escreva("\n=> ", n1, "^", n2, " = ", res, "\n") registrar_hist_calc(n1 + "^" + n2 + " = " + res) pare
          caso 6:
            se (n1 < 0) { escreva("\n[ERRO] Raiz negativa!\n") }
            senao { res = mat.raiz(n1, 2.0) escreva("\n=> √", n1, " = ", res, "\n") registrar_hist_calc("√" + n1 + " = " + res) } pare
          caso 7: res = (n1 * n2) / 100.0 escreva("\n=> ", n1, "% de ", n2, " = ", res, "\n") registrar_hist_calc(n1 + "% de " + n2 + " = " + res) pare
          caso 8: escreva("\n=> Maior: ", mat.maior_numero(n1, n2), "\n") pare
          caso 9: escreva("\n=> Menor: ", mat.menor_numero(n1, n2), "\n") pare
          caso 10:
            se (n1 <= 0 ou n2 <= 0 ou n2 == 1) { escreva("\n[ERRO] Valores inválidos!\n") }
            senao { res = mat.logaritmo(n1, n2) escreva("\n=> log = ", res, "\n") } pare
          caso 11: escreva("\n=> Arredondado: ", mat.arredondar(n1, 0), "\n") pare
          caso 12: escreva("\n=> |", n1, "| = ", mat.valor_absoluto(n1), "\n") pare
          caso 13:
            se (n1 < 0 ou n1 != mat.arredondar(n1, 0)) { escreva("\n[ERRO] Apenas inteiros positivos!\n") }
            senao {
              real fat = 1.0
              para (inteiro i = 1; i <= n1; i++) { fat = fat * i }
              escreva("\n=> ", n1, "! = ", fat, "\n")
            } pare
        }
        pausar()
      }
      senao se (op == 14) {
        real a, b, c
        escreva("\nEquação: ax² + bx + c = 0\n")
        escreva("a: ") leia(a) escreva("b: ") leia(b) escreva("c: ") leia(c)
        se (a == 0) { escreva("[ERRO] 'a' não pode ser zero!\n") }
        senao {
          real delta = (b * b) - (4.0 * a * c)
          escreva("\n  Delta (Δ) = ", mat.arredondar(delta, 4), "\n")
          se (delta < 0) {
            escreva("  Sem raízes reais.\n")
          } senao {
            real x1 = (-b + mat.raiz(delta, 2.0)) / (2.0 * a)
            real x2 = (-b - mat.raiz(delta, 2.0)) / (2.0 * a)
            escreva("  x'  = ", mat.arredondar(x1, 4), "\n")
            escreva("  x'' = ", mat.arredondar(x2, 4), "\n")
            registrar_hist_calc("Bhaskara: x'=" + mat.arredondar(x1, 2) + " x''=" + mat.arredondar(x2, 2))
          }
        }
        pausar()
      }
      senao se (op == 15) {
        escreva("\n─── HISTÓRICO DA CALCULADORA ───\n")
        se (calc_total_hist == 0) { escreva("  Nenhuma conta registrada.\n") }
        senao {
          para (inteiro i = 0; i < calc_total_hist; i++) {
            escreva("  ", i + 1, ". ", calc_historico[i], "\n")
          }
        }
        pausar()
      }
    }
  }

  funcao app_tarefas()
  {
    inteiro op = 0
    enquanto (op != 5) {
      cabecalho("LISTA DE TAREFAS (TO-DO)")
      inteiro qtd = 0
      para (inteiro i = 0; i < total_tarefas; i++) {
        se (tarefas_dono[i] == usuario_logado) {
          qtd++
          se (tarefas_feita[i]) { escreva("  [", i, "] [✓] ", tarefas_texto[i], "\n") }
          senao { escreva("  [", i, "] [ ] ", tarefas_texto[i], "\n") }
        }
      }
      se (qtd == 0) { escreva("  (Nenhuma tarefa pendente!)\n") }

      escreva("\n──────────────────────────────────────────────────────────────\n")
      escreva(" 1. Nova   2. Concluir/Reabrir (+15 XP)   3. Excluir   4. Limpar Feitas   5. Voltar\n")
      escreva("Escolha: ") leia(op)

      se (op == 1) {
        se (total_tarefas < 30) {
          cadeia desc
          escreva("\nDescrição da tarefa: ") leia(desc)
          tarefas_texto[total_tarefas] = desc
          tarefas_feita[total_tarefas] = falso
          tarefas_dono[total_tarefas]  = usuario_logado
          total_tarefas++
          escreva("[+] Adicionada!\n")
        } senao { escreva("[X] Lista cheia!\n") }
        pausa_ms(800)
      }
      senao se (op == 2) {
        inteiro id
        escreva("\nID da tarefa: ") leia(id)
        se (id >= 0 e id < total_tarefas e tarefas_dono[id] == usuario_logado) {
          tarefas_feita[id] = nao tarefas_feita[id]
          se (tarefas_feita[id]) { ganhar_xp(15) escreva("[+] Tarefa concluída! (+15 XP)\n") }
          senao { escreva("[!] Tarefa reaberta.\n") }
        } senao { escreva("[X] ID inválido!\n") }
        pausa_ms(900)
      }
      senao se (op == 3) {
        inteiro id
        escreva("\nID para excluir: ") leia(id)
        se (id >= 0 e id < total_tarefas e tarefas_dono[id] == usuario_logado) {
          para (inteiro j = id; j < total_tarefas - 1; j++) {
            tarefas_texto[j] = tarefas_texto[j+1]
            tarefas_feita[j] = tarefas_feita[j+1]
            tarefas_dono[j]  = tarefas_dono[j+1]
          }
          total_tarefas--
          escreva("[+] Excluída!\n")
        }
        pausa_ms(800)
      }
      senao se (op == 4) {
        inteiro i = 0
        enquanto (i < total_tarefas) {
          se (tarefas_dono[i] == usuario_logado e tarefas_feita[i]) {
            para (inteiro j = i; j < total_tarefas - 1; j++) {
              tarefas_texto[j] = tarefas_texto[j+1]
              tarefas_feita[j] = tarefas_feita[j+1]
              tarefas_dono[j]  = tarefas_dono[j+1]
            }
            total_tarefas--
          } senao { i++ }
        }
        escreva("[+] Tarefas concluídas limpas!\n")
        pausa_ms(900)
      }
    }
  }

  funcao app_portumail()
  {
    inteiro op = 0
    enquanto (op != 4) {
      cabecalho("PORTUMAIL - CORREIO INTERNO")
      escreva("  1. Caixa de Entrada (", contar_nao_lidos(usuario_logado), " nova(s))\n")
      escreva("  2. Escrever Mensagem\n")
      escreva("  3. Excluir Mensagem\n")
      escreva("  4. Voltar\n")
      escreva("Escolha: ") leia(op)

      se (op == 1) {
        cabecalho("CAIXA DE ENTRADA - " + txt.caixa_alta(usuario_logado))
        inteiro achou = 0
        para (inteiro i = 0; i < total_mails; i++) {
          se (mail_destinatario[i] == usuario_logado) {
            achou++
            se (mail_lido[i]) { escreva(" [", i, "] (Lido) ") }
            senao { escreva(" [", i, "] [NOVO] ") }
            escreva("De: ", mail_remetente[i], " | ", mail_assunto[i], "\n")
          }
        }
        se (achou == 0) { escreva("  Caixa vazia.\n") pausar() }
        senao {
          inteiro id_m
          escreva("\nID para ler (-1 voltar): ") leia(id_m)
          se (id_m >= 0 e id_m < total_mails e mail_destinatario[id_m] == usuario_logado) {
            mail_lido[id_m] = verdadeiro
            cabecalho("MENSAGEM #" + id_m)
            escreva(" De:      ", mail_remetente[id_m], "\n")
            escreva(" Assunto: ", mail_assunto[id_m], "\n")
            linha_meio()
            escreva(" ", mail_corpo[id_m], "\n")
            pausar()
          }
        }
      }
      senao se (op == 2) {
        se (total_mails >= 30) { escreva("\n[X] Servidor cheio!\n") pausa_ms(1000) }
        senao {
          cadeia dest, ass, corpo
          escreva("\nDestinatário (usuário): ") leia(dest)
          se (obter_indice_usuario(dest) == -1) { escreva("[X] Usuário não encontrado.\n") }
          senao {
            escreva("Assunto: ") leia(ass)
            escreva("Mensagem: ") leia(corpo)
            mail_remetente[total_mails]    = usuario_logado
            mail_destinatario[total_mails] = dest
            mail_assunto[total_mails]      = ass
            mail_corpo[total_mails]        = corpo
            mail_lido[total_mails]         = falso
            total_mails++
            escreva("\n[+] Enviado para ", dest, "!\n")
          }
          pausa_ms(1200)
        }
      }
      senao se (op == 3) {
        inteiro id_del
        escreva("\nID para excluir (-1 cancelar): ") leia(id_del)
        se (id_del >= 0 e id_del < total_mails e mail_destinatario[id_del] == usuario_logado) {
          para (inteiro j = id_del; j < total_mails - 1; j++) {
            mail_remetente[j]    = mail_remetente[j+1]
            mail_destinatario[j] = mail_destinatario[j+1]
            mail_assunto[j]      = mail_assunto[j+1]
            mail_corpo[j]        = mail_corpo[j+1]
            mail_lido[j]         = mail_lido[j+1]
          }
          total_mails--
          escreva("[+] Excluído!\n")
          pausa_ms(900)
        }
      }
    }
  }

  funcao app_player_musica()
  {
    inteiro op = 0
    enquanto (op != 5) {
      cabecalho("PORTUMUSIC PLAYER (ESPECTRO ASCII)")
      escreva("  1. ♪ Beethoven - 5ª Sinfonia\n")
      escreva("  2. ♪ Batidão do Portugol (Remix)\n")
      escreva("  3. ♪ Lo-Fi para Programar (Foco)\n")
      escreva("  4. ♪ Synthwave Cyberpunk 2099\n")
      escreva("  5. Sair\n")
      escreva("Escolha: ") leia(op)

      se (op >= 1 e op <= 4) {
        cadeia faixa = ""
        escolha (op) {
          caso 1: faixa = "Beethoven - 5ª Sinfonia" pare
          caso 2: faixa = "Batidão do Portugol (Remix)" pare
          caso 3: faixa = "Lo-Fi para Programar" pare
          caso 4: faixa = "Synthwave Cyberpunk 2099" pare
        }
        para (inteiro i = 1; i <= 16; i++) {
          limpa()
          linha_topo()
          escreva(b_esq(), "♪ TOCANDO: ", faixa, "\n")
          linha_meio()
          escreva("\n   ")
          para (inteiro b = 0; b < 14; b++) {
            inteiro alt = u.sorteia(1, 7)
            para (inteiro a = 0; a < alt; a++) { escreva("▓") }
            escreva(" ")
          }
          escreva("\n\n  [")
          para (inteiro p = 1; p <= 16; p++) {
            se (p <= i) { escreva("═") } senao { escreva("─") }
          }
          escreva("] ", i, "s / 16s\n")
          linha_base()
          pausa_ms(220)
        }
        pausar()
      }
    }
  }

  funcao app_calendario()
  {
    inteiro op_cal = 0
    enquanto (op_cal != 6) {
      cabecalho("CALENDÁRIO PORTUGOS")
      escreva("  1. Data e Hora Atual\n")
      escreva("  2. Painel do Mês (Hoje Destacado)\n")
      escreva("  3. Adicionar Lembrete\n")
      escreva("  4. Meus Lembretes\n")
      escreva("  5. Excluir Lembrete\n")
      escreva("  6. Voltar\n")
      escreva("Escolha: ") leia(op_cal)

      se (op_cal == 1) {
        inteiro h = cal.hora_atual(falso), m = cal.minuto_atual()
        escreva("\n  Data: ", cal.dia_mes_atual(), "/", cal.mes_atual(), "/", cal.ano_atual(), "\n")
        escreva("  Hora: ")
        se (h < 10) { escreva("0") } escreva(h, ":")
        se (m < 10) { escreva("0") } escreva(m, "\n")
        pausar()
      } senao se (op_cal == 2) {
        inteiro m = cal.mes_atual(), hoje = cal.dia_mes_atual(), max_d = 31
        cadeia nome_mes = ""
        escolha (m) {
          caso 1: nome_mes = "JANEIRO" pare   caso 2: nome_mes = "FEVEREIRO" max_d = 28 pare
          caso 3: nome_mes = "MARÇO" pare     caso 4: nome_mes = "ABRIL" max_d = 30 pare
          caso 5: nome_mes = "MAIO" pare      caso 6: nome_mes = "JUNHO" max_d = 30 pare
          caso 7: nome_mes = "JULHO" pare     caso 8: nome_mes = "AGOSTO" pare
          caso 9: nome_mes = "SETEMBRO" max_d = 30 pare caso 10: nome_mes = "OUTUBRO" pare
          caso 11: nome_mes = "NOVEMBRO" max_d = 30 pare caso 12: nome_mes = "DEZEMBRO" pare
        }
        escreva("\n  ─── ", nome_mes, " / ", cal.ano_atual(), " ───\n  ")
        para (inteiro dia = 1; dia <= max_d; dia++) {
          se (dia == hoje) {
            se (dia < 10) { escreva("[0", dia, "] ") } senao { escreva("[", dia, "] ") }
          } senao {
            se (dia < 10) { escreva("  0", dia, " ") } senao { escreva("  ", dia, " ") }
          }
          se (dia % 7 == 0) { escreva("\n  ") }
        }
        escreva("\n")
        pausar()
      } senao se (op_cal == 3) {
        se (total_lembretes < 20) {
          inteiro m = 0, d = 0
          faca { escreva("\nMês (1-12): ") leia(m) } enquanto (m < 1 ou m > 12)
          inteiro max_d = 31
          se (m == 4 ou m == 6 ou m == 9 ou m == 11) { max_d = 30 }
          senao se (m == 2) { max_d = 29 }
          faca { escreva("Dia (1-", max_d, "): ") leia(d) } enquanto (d < 1 ou d > max_d)
          lembretes_meses[total_lembretes] = m
          lembretes_dias[total_lembretes]  = d
          lembretes_donos[total_lembretes] = usuario_logado
          escreva("Aviso: ") leia(lembretes_textos[total_lembretes])
          total_lembretes++
          escreva("[+] Lembrete salvo!\n")
        } senao { escreva("[X] Memória cheia!\n") }
        pausa_ms(1000)
      } senao se (op_cal == 4) {
        escreva("\n─── MEUS LEMBRETES ───\n")
        inteiro ach = 0
        para (inteiro i = 0; i < total_lembretes; i++) {
          se (lembretes_donos[i] == usuario_logado) {
            ach++
            escreva(" • ", lembretes_dias[i], "/", lembretes_meses[i], " -> ", lembretes_textos[i], "\n")
          }
        }
        se (ach == 0) { escreva("  Nenhum lembrete.\n") }
        pausar()
      } senao se (op_cal == 5) {
        inteiro ach = 0
        para (inteiro i = 0; i < total_lembretes; i++) {
          se (lembretes_donos[i] == usuario_logado) {
            ach++ escreva(" [", i, "] ", lembretes_dias[i], "/", lembretes_meses[i], " -> ", lembretes_textos[i], "\n")
          }
        }
        se (ach > 0) {
          inteiro id_ex
          escreva("\nID para excluir (-1 cancelar): ") leia(id_ex)
          se (id_ex >= 0 e id_ex < total_lembretes e lembretes_donos[id_ex] == usuario_logado) {
            para (inteiro i = id_ex; i < total_lembretes - 1; i++) {
              lembretes_dias[i]   = lembretes_dias[i+1]
              lembretes_meses[i]  = lembretes_meses[i+1]
              lembretes_textos[i] = lembretes_textos[i+1]
              lembretes_donos[i]  = lembretes_donos[i+1]
            }
            total_lembretes--
            escreva("[+] Removido!\n")
          }
        }
        pausa_ms(900)
      }
    }
  }

  funcao app_gerador_graficos()
  {
    inteiro op = 0
    enquanto (op != 5) {
      cabecalho("CRIADOR DE GRÁFICOS ASCII V2.0")
      escreva("  1. Gráfico de Barras\n")
      escreva("  2. Função Linear (y = ax + b)\n")
      escreva("  3. Função Quadrática (y = ax² + bx + c)\n")
      escreva("  4. Função Logarítmica (y = a * log_b(x))\n")
      escreva("  5. Voltar\n")
      escreva("Escolha: ") leia(op)

      se (op == 1) {
        inteiro qtd
        escreva("\nQuantas barras? (1 a 5): ") leia(qtd)
        se (qtd > 0 e qtd <= 5) {
          cadeia nomes[5]
          real valores[5], maior = 0.0
          para (inteiro i = 0; i < qtd; i++) {
            escreva("Nome ", i + 1, ": ") leia(nomes[i])
            escreva("Valor ", i + 1, ": ") leia(valores[i])
            se (valores[i] > maior) { maior = valores[i] }
          }
          escreva("\n              0         50%       100%\n")
          escreva("              |.........|.........|\n")
          para (inteiro i = 0; i < qtd; i++) {
            inteiro tam_b = 0
            se (maior > 0) { tam_b = mat.arredondar((valores[i] / maior) * 20, 0) }
            cadeia rot = nomes[i]
            enquanto (txt.numero_caracteres(rot) < 12) { rot = " " + rot }
            escreva(rot, " |")
            para (inteiro j = 0; j < tam_b; j++) { escreva("█") }
            escreva(" (", valores[i], ")\n")
          }
        }
        pausar()
      } senao se (op >= 2 e op <= 4) {
        real a = 0.0, b = 0.0, c = 0.0
        se (op == 2) { escreva("a: ") leia(a) escreva("b: ") leia(b) }
        senao se (op == 3) { escreva("a: ") leia(a) escreva("b: ") leia(b) escreva("c: ") leia(c) }
        senao {
          escreva("a: ") leia(a) escreva("base b: ") leia(b)
          enquanto (b <= 0 ou b == 1) { escreva("Base (>0 e !=1): ") leia(b) }
        }
        escreva("\n              -20       -10        0       +10       +20\n")
        escreva("               |.........|.........|.........|.........|\n")
        para (inteiro x = -10; x <= 10; x++) {
          real y = 0.0
          logico def = verdadeiro
          se (op == 2) { y = (a * x) + b }
          senao se (op == 3) { y = (a * x * x) + (b * x) + c }
          senao {
            se (x <= 0) { def = falso }
            senao { y = a * mat.logaritmo(x * 1.0, b) }
          }
          cadeia rx = "X=" + x
          enquanto (txt.numero_caracteres(rx) < 5) { rx = " " + rx }
          se (nao def) { escreva(rx, "    |                   |                    (Indefinido)\n") }
          senao {
            inteiro col = 20 + mat.arredondar(y, 0)
            se (col < 0) { col = 0 } se (col > 40) { col = 40 }
            escreva(rx, "    |")
            para (inteiro e_i = 0; e_i <= 40; e_i++) {
              se (e_i == col) { escreva("█") }
              senao se (e_i == 20) { escreva("|") }
              senao se (e_i % 10 == 0) { escreva(".") }
              senao { escreva(" ") }
            }
            escreva(" [Y=", mat.arredondar(y, 2), "]\n")
          }
        }
        pausar()
      }
    }
  }

  funcao app_agenda()
  {
    inteiro op = 0
    enquanto (op != 5) {
      cabecalho("AGENDA DE CONTATOS")
      escreva("  1. Adicionar   2. Listar   3. Editar   4. Excluir   5. Voltar\n")
      escreva("Escolha: ") leia(op)

      se (op == 1) {
        se (total_contatos < 20) {
          escreva("\nNome: ") leia(agenda_nomes[total_contatos])
          escreva("Telefone: ") leia(agenda_fones[total_contatos])
          agenda_donos[total_contatos] = usuario_logado
          total_contatos++
          escreva("[+] Salvo!\n")
        } senao { escreva("[X] Lotada!\n") }
        pausa_ms(900)
      } senao se (op == 2) {
        escreva("\n─── CONTATOS ───\n")
        inteiro ach = 0
        para (inteiro i = 0; i < total_contatos; i++) {
          se (agenda_donos[i] == usuario_logado) { ach++ escreva(" • ", agenda_nomes[i], " | ", agenda_fones[i], "\n") }
        }
        se (ach == 0) { escreva("  Vazia.\n") }
        pausar()
      } senao se (op == 3 ou op == 4) {
        cadeia busca
        escreva("\nNome exato: ") leia(busca)
        logico ach = falso
        para (inteiro i = 0; i < total_contatos; i++) {
          se (agenda_donos[i] == usuario_logado e txt.caixa_alta(agenda_nomes[i]) == txt.caixa_alta(busca)) {
            ach = verdadeiro
            se (op == 3) {
              escreva("Novo Nome: ") leia(agenda_nomes[i])
              escreva("Novo Fone: ") leia(agenda_fones[i])
              escreva("[+] Atualizado!\n")
            } senao {
              para (inteiro j = i; j < total_contatos - 1; j++) {
                agenda_nomes[j] = agenda_nomes[j+1]
                agenda_fones[j] = agenda_fones[j+1]
                agenda_donos[j] = agenda_donos[j+1]
              }
              total_contatos--
              escreva("[+] Excluído!\n")
            }
            pare
          }
        }
        se (nao ach) { escreva("[X] Não encontrado.\n") }
        pausa_ms(1000)
      }
    }
  }

  funcao app_cofre()
  {
    cabecalho("COFRE DE SENHAS - AUTENTICAÇÃO")
    cadeia s_dig
    escreva("Digite sua senha de login: ") leia(s_dig)
    se (s_dig != banco_senhas[obter_indice_usuario(usuario_logado)]) {
      escreva("\n[X] Acesso Negado!\n") pausa_ms(1200) retorne
    }

    inteiro op = 0
    enquanto (op != 6) {
      cabecalho("MEU COFRE SEGURO")
      escreva("  1. Guardar Nova Senha   4. Excluir Senha\n")
      escreva("  2. Ver Minhas Senhas    5. Gerador de Senhas Fortes\n")
      escreva("  3. Editar Senha         6. Trancar Cofre e Sair\n")
      escreva("Escolha: ") leia(op)

      se (op == 1) {
        se (total_cofre < 20) {
          escreva("\nServiço: ") leia(cofre_servicos[total_cofre])
          escreva("Senha: ") leia(cofre_senhas_salvas[total_cofre])
          cofre_donos[total_cofre] = usuario_logado
          total_cofre++
          escreva("[+] Guardada!\n")
        }
        pausa_ms(900)
      } senao se (op == 2) {
        inteiro ach = 0
        para (inteiro i = 0; i < total_cofre; i++) {
          se (cofre_donos[i] == usuario_logado) { ach++ escreva(" • ", cofre_servicos[i], " | ", cofre_senhas_salvas[i], "\n") }
        }
        se (ach == 0) { escreva("  Cofre vazio.\n") }
        pausar()
      } senao se (op == 3 ou op == 4) {
        cadeia b
        escreva("\nNome do serviço: ") leia(b)
        para (inteiro i = 0; i < total_cofre; i++) {
          se (cofre_donos[i] == usuario_logado e txt.caixa_alta(cofre_servicos[i]) == txt.caixa_alta(b)) {
            se (op == 3) { escreva("Nova senha: ") leia(cofre_senhas_salvas[i]) escreva("[+] Atualizada!\n") }
            senao {
              para (inteiro j = i; j < total_cofre - 1; j++) {
                cofre_servicos[j]      = cofre_servicos[j+1]
                cofre_senhas_salvas[j] = cofre_senhas_salvas[j+1]
                cofre_donos[j]         = cofre_donos[j+1]
              }
              total_cofre--
              escreva("[+] Removida!\n")
            }
            pare
          }
        }
        pausa_ms(900)
      } senao se (op == 5) {
        cadeia pool[44] = {
          "A","B","C","D","E","F","G","H","J","K","M","N","P","Q","R","S","T","W","X","Y","Z",
          "a","b","c","d","e","f","g","h","k","m","n","p","q","r","s","t","2","3","4","5","6","7","@"
        }
        inteiro tam
        escreva("\nTamanho (6 a 24): ") leia(tam)
        se (tam < 6) { tam = 6 } se (tam > 24) { tam = 24 }
        cadeia ger = ""
        para (inteiro i = 0; i < tam; i++) { ger = ger + pool[u.sorteia(0, 43)] }
        escreva("\n  >> SENHA FORTE: [ ", ger, " ]\n")
        pausar()
      }
    }
  }

  funcao remover_arquivo_por_id(inteiro id_del)
  {
    para (inteiro j = id_del; j < total_arquivos - 1; j++) {
      nomes_arquivos[j]     = nomes_arquivos[j+1]
      conteudos_arquivos[j] = conteudos_arquivos[j+1]
      donos_arquivos[j]     = donos_arquivos[j+1]
      eh_zip[j]             = eh_zip[j+1]
      senhas_arquivos[j]    = senhas_arquivos[j+1]
    }
    total_arquivos--
    nomes_arquivos[total_arquivos]     = ""
    conteudos_arquivos[total_arquivos] = ""
    donos_arquivos[total_arquivos]     = ""
    eh_zip[total_arquivos]             = falso
    senhas_arquivos[total_arquivos]    = ""
  }

  funcao app_gerenciador_arquivos()
  {
    inteiro op = 0
    enquanto (op != 4) {
      cabecalho("GERENCIADOR DE ARQUIVOS (" + total_arquivos + "/40)")
      inteiro qtd = 0
      para (inteiro i = 0; i < total_arquivos; i++) {
        se (donos_arquivos[i] == usuario_logado) {
          qtd++
          escreva(" [", i, "] ", nomes_arquivos[i])
          se (eh_zip[i]) { escreva(" [ZIP]") }
          senao { escreva(" (", txt.numero_caracteres(conteudos_arquivos[i]), " bytes)") }
          escreva("\n")
        }
      }
      se (qtd == 0) { escreva("  (Nenhum arquivo pessoal)\n") }

      escreva("\n 1. Ler   2. Renomear   3. Excluir   4. Voltar\nEscolha: ") leia(op)
      se (op >= 1 e op <= 3 e qtd > 0) {
        inteiro id
        escreva("ID do arquivo: ") leia(id)
        se (id >= 0 e id < total_arquivos e donos_arquivos[id] == usuario_logado) {
          se (op == 1) {
            se (eh_zip[id]) { escreva("[X] Abra ZIPs no PortuZIP.\n") pausa_ms(1000) }
            senao { cabecalho(nomes_arquivos[id]) escreva(conteudos_arquivos[id], "\n") pausar() }
          } senao se (op == 2) {
            cadeia nn
            escreva("Novo nome (com extensão): ") leia(nn)
            nomes_arquivos[id] = nn
            escreva("[+] Renomeado!\n") pausa_ms(800)
          } senao {
            remover_arquivo_por_id(id)
            escreva("[+] Excluído!\n") pausa_ms(800)
          }
        }
      }
    }
  }

  funcao app_bloco_avancado()
  {
    inteiro op = 0
    enquanto (op != 6) {
      cabecalho("BLOCO DE NOTAS AVANÇADO (.TXT)")
      escreva("  1. Novo Documento (.txt)     4. Buscar Palavra em Notas\n")
      escreva("  2. Ler + Estatísticas        5. Excluir Documento\n")
      escreva("  3. Editar (Substituir/Add)   6. Voltar\n")
      escreva("Escolha: ") leia(op)

      se (op == 1) {
        se (total_arquivos < 40) {
          cadeia nome, txt_c
          escreva("\nNome (sem .txt): ") leia(nome)
          escreva("Conteúdo:\n> ") leia(txt_c)
          nomes_arquivos[total_arquivos]     = nome + ".txt"
          conteudos_arquivos[total_arquivos] = txt_c
          donos_arquivos[total_arquivos]     = usuario_logado
          eh_zip[total_arquivos]             = falso
          senhas_arquivos[total_arquivos]    = ""
          total_arquivos++
          escreva("\n[+] Salvo!\n")
        } senao { escreva("[X] Disco cheio!\n") }
        pausa_ms(1000)
      }
      senao se (op == 4) {
        cadeia termo
        escreva("\nPalavra para buscar nas suas notas: ") leia(termo)
        inteiro ach = 0
        para (inteiro i = 0; i < total_arquivos; i++) {
          se (donos_arquivos[i] == usuario_logado e txt.posicao_texto(".txt", nomes_arquivos[i], 0) != -1) {
            se (txt.posicao_texto(txt.caixa_alta(termo), txt.caixa_alta(conteudos_arquivos[i]), 0) != -1) {
              escreva("  [", i, "] Encontrado em: ", nomes_arquivos[i], "\n")
              ach++
            }
          }
        }
        se (ach == 0) { escreva("  Nenhuma nota contém '", termo, "'.\n") }
        pausar()
      }
      senao se (op == 2 ou op == 3 ou op == 5) {
        inteiro ach = 0
        para (inteiro i = 0; i < total_arquivos; i++) {
          se (donos_arquivos[i] == usuario_logado e eh_zip[i] == falso e txt.posicao_texto(".txt", nomes_arquivos[i], 0) != -1) {
            escreva(" [", i, "] - ", nomes_arquivos[i], "\n") ach++
          }
        }
        se (ach == 0) { escreva("  Nenhuma nota encontrada.\n") pausa_ms(1000) }
        senao {
          inteiro id
          escreva("\nID (-1 cancelar): ") leia(id)
          se (id >= 0 e id < total_arquivos e donos_arquivos[id] == usuario_logado) {
            se (op == 2) {
              cadeia c = conteudos_arquivos[id]
              inteiro chars = txt.numero_caracteres(c), palavras = 0
              se (aparar(c) != "") {
                palavras = 1
                para (inteiro k = 0; k < chars; k++) {
                  cadeia ch = txt.extrair_subtexto(c, k, k + 1)
                  se (ch == " " ou ch == "\n") { palavras++ }
                }
              }
              cabecalho("NOTA: " + nomes_arquivos[id])
              escreva(c, "\n")
              linha_meio()
              escreva("  Estatísticas: ", chars, " caracteres | ~", palavras, " palavras\n")
              pausar()
            } senao se (op == 3) {
              inteiro modo_e
              cadeia novo_t
              escreva("\n[1] Adicionar ao final  [2] Substituir tudo: ") leia(modo_e)
              escreva("Texto:\n> ") leia(novo_t)
              se (modo_e == 2) { conteudos_arquivos[id] = novo_t }
              senao { conteudos_arquivos[id] = conteudos_arquivos[id] + "\n" + novo_t }
              escreva("[+] Atualizado!\n") pausa_ms(900)
            } senao {
              remover_arquivo_por_id(id)
              escreva("[+] Excluído!\n") pausa_ms(900)
            }
          }
        }
      }
    }
  }

  funcao app_portuzip()
  {
    inteiro op_zip = 0
    enquanto (op_zip != 6) {
      cabecalho("PORTUZIP V4.0 - COMPACTADOR")
      escreva("  1. Compactar Códigos (.por)\n")
      escreva("  2. Compactar Notas (.txt)\n")
      escreva("  3. Compactar Agenda de Contatos\n")
      escreva("  4. Extrair / Ver .ZIP\n")
      escreva("  5. Excluir .ZIP\n")
      escreva("  6. Voltar\n")
      escreva("Escolha: ") leia(op_zip)

      se (op_zip == 1 ou op_zip == 2) {
        cadeia ext = ".por"
        se (op_zip == 2) { ext = ".txt" }
        inteiro sel[20], qtd_s = 0, id_s = 0, ach = 0
        para (inteiro i = 0; i < total_arquivos; i++) {
          se (donos_arquivos[i] == usuario_logado e txt.posicao_texto(ext, nomes_arquivos[i], 0) != -1 e nao eh_zip[i]) {
            escreva(" [", i, "] ", nomes_arquivos[i], "\n") ach++
          }
        }
        se (ach == 0 ou total_arquivos >= 40) { escreva("  Nada disponível ou disco cheio.\n") pausa_ms(1100) }
        senao {
          enquanto (id_s != -1 e qtd_s < 20) {
            escreva("ID (-1 finalizar): ") leia(id_s)
            se (id_s >= 0 e id_s < total_arquivos e donos_arquivos[id_s] == usuario_logado) {
              sel[qtd_s] = id_s qtd_s++ escreva(" -> Adicionado!\n")
            }
          }
          se (qtd_s > 0) {
            cadeia nz, cf = "", qs, sz = ""
            escreva("Nome do ZIP (sem .zip): ") leia(nz)
            escreva("Proteger com senha? (S/N): ") leia(qs)
            se (txt.caixa_alta(qs) == "S") { escreva("Senha: ") leia(sz) }
            para (inteiro j = 0; j < qtd_s; j++) {
              cf = cf + "FILE:" + nomes_arquivos[sel[j]] + "\n" + conteudos_arquivos[sel[j]] + "\n---\n"
            }
            nomes_arquivos[total_arquivos]     = nz + ".zip"
            conteudos_arquivos[total_arquivos] = cf
            donos_arquivos[total_arquivos]     = usuario_logado
            eh_zip[total_arquivos]             = verdadeiro
            senhas_arquivos[total_arquivos]    = sz
            total_arquivos++
            escreva("[+] Pacote criado!\n") pausa_ms(1100)
          }
        }
      } senao se (op_zip == 3 e total_arquivos < 40) {
        cadeia nb, bk = "--- BACKUP CONTATOS ---\n", qs, sz = ""
        escreva("Nome do backup (sem .zip): ") leia(nb)
        escreva("Senha? (S/N): ") leia(qs)
        se (txt.caixa_alta(qs) == "S") { escreva("Senha: ") leia(sz) }
        inteiro c_s = 0
        para (inteiro c = 0; c < total_contatos; c++) {
          se (agenda_donos[c] == usuario_logado) { bk = bk + agenda_nomes[c] + " | " + agenda_fones[c] + "\n" c_s++ }
        }
        se (c_s > 0) {
          nomes_arquivos[total_arquivos]     = nb + ".zip"
          conteudos_arquivos[total_arquivos] = bk
          donos_arquivos[total_arquivos]     = usuario_logado
          eh_zip[total_arquivos]             = verdadeiro
          senhas_arquivos[total_arquivos]    = sz
          total_arquivos++
          escreva("[+] Backup salvo!\n")
        } senao { escreva("[X] Agenda vazia!\n") }
        pausa_ms(1100)
      } senao se (op_zip == 4 ou op_zip == 5) {
        inteiro ach = 0
        para (inteiro i = 0; i < total_arquivos; i++) {
          se (donos_arquivos[i] == usuario_logado e eh_zip[i]) {
            escreva(" [", i, "] ", nomes_arquivos[i])
            se (senhas_arquivos[i] != "") { escreva(" [PROTEGIDO]") }
            escreva("\n") ach++
          }
        }
        se (ach == 0) { escreva("  Nenhum ZIP.\n") pausa_ms(1000) }
        senao {
          inteiro iz
          escreva("ID (-1 cancelar): ") leia(iz)
          se (iz >= 0 e iz < total_arquivos e donos_arquivos[iz] == usuario_logado e eh_zip[iz]) {
            logico ok = verdadeiro
            se (senhas_arquivos[iz] != "") {
              cadeia ts
              escreva("Senha: ") leia(ts)
              se (ts != senhas_arquivos[iz]) { ok = falso escreva("[X] Incorreta!\n") pausa_ms(1000) }
            }
            se (ok) {
              se (op_zip == 4) { cabecalho("ZIP: " + nomes_arquivos[iz]) escreva(conteudos_arquivos[iz], "\n") pausar() }
              senao { remover_arquivo_por_id(iz) escreva("[+] Excluído!\n") pausa_ms(900) }
            }
          }
        }
      }
    }
  }

  // =========================================================================
  //                        CONFIGURAÇÕES E WI-FI
  // =========================================================================

  funcao inteiro abrir_configuracoes()
  {
    inteiro op = 0
    enquanto (op != 11) {
      inteiro meu_i = obter_indice_usuario(usuario_logado)
      cabecalho("CONFIGURAÇÕES DO SISTEMA")
      escreva("  1. Alterar Minha Senha            7. Mudar Tema Visual da UI\n")
      escreva("  2. Alterar Nome de Usuário        8. Modo Turbo (")
      se (modo_turbo) { escreva("LIGADO)\n") } senao { escreva("DESLIGADO)\n") }
      escreva("  3. Criar Novo Usuário (Admin)     9. Fazer Logout\n")
      escreva("  4. Gerenciar Admins (Admin)      10. Reiniciar Sistema\n")
      escreva("  5. Neofetch / Hardware           11. Voltar ao Terminal\n")
      escreva("  6. Configurações de Wi-Fi\n")
      escreva("Escolha: ") leia(op)

      escolha (op) {
        caso 1:
          cadeia sa, ns, cs
          escreva("\nSenha atual: ") leia(sa)
          se (sa == banco_senhas[meu_i]) {
            escreva("Nova senha: ") leia(ns) escreva("Confirme: ") leia(cs)
            se (ns == cs) { banco_senhas[meu_i] = ns escreva("[+] Alterada!\n") }
            senao { escreva("[X] Não coincidem.\n") }
          } senao { escreva("[X] Incorreta.\n") }
          pausa_ms(1200) pare

        caso 2:
          cadeia sd, nu
          escreva("\nSenha atual: ") leia(sd)
          se (sd == banco_senhas[meu_i]) {
            escreva("Novo usuário: ") leia(nu)
            se (obter_indice_usuario(nu) != -1 e nu != usuario_logado) { escreva("[X] Já existe.\n") }
            senao {
              para (inteiro i = 0; i < total_arquivos; i++)  { se (donos_arquivos[i] == usuario_logado) { donos_arquivos[i] = nu } }
              para (inteiro i = 0; i < total_contatos; i++)  { se (agenda_donos[i] == usuario_logado) { agenda_donos[i] = nu } }
              para (inteiro i = 0; i < total_cofre; i++)     { se (cofre_donos[i] == usuario_logado) { cofre_donos[i] = nu } }
              para (inteiro i = 0; i < total_tarefas; i++)   { se (tarefas_dono[i] == usuario_logado) { tarefas_dono[i] = nu } }
              para (inteiro i = 0; i < total_lembretes; i++) { se (lembretes_donos[i] == usuario_logado) { lembretes_donos[i] = nu } }
              banco_usuarios[meu_i] = nu
              usuario_logado = nu
              escreva("[+] Nome alterado!\n")
            }
          } senao { escreva("[X] Incorreta.\n") }
          pausa_ms(1200) pare

        caso 3:
          se (nao eh_admin[meu_i]) { escreva("\n[X] Apenas Admin!\n") }
          senao se (total_usuarios >= 10) { escreva("\n[X] Limite atingido!\n") }
          senao {
            cadeia nn, sn
            escreva("\nNovo usuário: ") leia(nn)
            se (obter_indice_usuario(nn) != -1) { escreva("[X] Já existe!\n") }
            senao {
              escreva("Senha: ") leia(sn)
              banco_usuarios[total_usuarios] = nn
              banco_senhas[total_usuarios]   = sn
              eh_admin[total_usuarios]       = falso
              xp_usuarios[total_usuarios]    = 0
              total_usuarios++
              escreva("[+] Usuário criado!\n")
            }
          }
          pausa_ms(1200) pare

        caso 4:
          se (nao eh_admin[meu_i]) { escreva("\n[X] Apenas Admin!\n") pausa_ms(1000) }
          senao {
            para (inteiro i = 0; i < total_usuarios; i++) {
              escreva(" [", i, "] ", banco_usuarios[i])
              se (eh_admin[i]) { escreva(" [ADMIN]") } escreva("\n")
            }
            inteiro ip
            escreva("ID para alternar Admin (-1 voltar): ") leia(ip)
            se (ip >= 0 e ip < total_usuarios e ip != meu_i) {
              eh_admin[ip] = nao eh_admin[ip]
              escreva("[+] Atualizado!\n") pausa_ms(900)
            }
          } pare

        caso 5: mostrar_neofetch() pausar() pare
        caso 6: menu_wifi() pare
        caso 7:
          escreva("\nTemas da Interface:\n [1] Clássico Duplo (╔═╗)\n [2] Minimalista (┌─┐)\n [3] Retrô Hacker (+=+)\nEscolha: ")
          inteiro t leia(t)
          se (t >= 1 e t <= 3) { tema_ui = t escreva("[+] Tema aplicado!\n") }
          pausa_ms(800) pare
        caso 8: modo_turbo = nao modo_turbo escreva("\n[+] Modo Turbo alterado!\n") pausa_ms(700) pare
        caso 9: retorne 1
        caso 10: retorne 2
        caso 11: retorne 0
      }
    }
    retorne 0
  }

  funcao menu_wifi()
  {
    inteiro op = 0
    enquanto (op != 5) {
      cabecalho("GERENCIADOR WI-FI")
      escreva("  1. Listar Redes   2. Conectar   3. Diagnóstico   4. Desconectar   5. Voltar\n")
      escreva("Escolha: ") leia(op)

      escolha (op) {
        caso 1:
          para (inteiro i = 0; i < 4; i++) {
            escreva(" [", i + 1, "] ", redes_disponiveis[i])
            se (senhas_wifi[i] == "") { escreva(" (Aberta)\n") } senao { escreva(" (Protegida)\n") }
          }
          pausar() pare
        caso 2:
          cadeia nr
          escreva("\nNome da rede: ") leia(nr)
          logico ach = falso
          para (inteiro i = 0; i < 4; i++) {
            se (txt.caixa_alta(redes_disponiveis[i]) == txt.caixa_alta(nr)) {
              ach = verdadeiro
              se (senhas_wifi[i] != "") {
                cadeia sw
                escreva("Senha: ") leia(sw)
                se (sw == senhas_wifi[i]) { wifi_conectado = verdadeiro rede_atual = redes_disponiveis[i] escreva("[+] Conectado!\n") }
                senao { escreva("[X] Senha incorreta!\n") }
              } senao { wifi_conectado = verdadeiro rede_atual = redes_disponiveis[i] escreva("[+] Conectado!\n") }
              pare
            }
          }
          se (nao ach) { escreva("[X] Rede não encontrada.\n") }
          pausa_ms(1100) pare
        caso 3:
          se (wifi_conectado) {
            escreva("\n  CONECTADO: ", rede_atual, " | IP: 192.168.", u.sorteia(1, 254), ".", u.sorteia(1, 254), " | Ping: ", u.sorteia(7, 35), "ms\n")
          } senao { escreva("\n  DESCONECTADO.\n") }
          pausar() pare
        caso 4: wifi_conectado = falso rede_atual = "" escreva("\n[+] Desconectado.\n") pausa_ms(800) pare
      }
    }
  }

  // =========================================================================
  //                    FLIPERAMA PORTUGOS (8 JOGOS SEM APOSTAS)
  // =========================================================================

  funcao abrir_jogos()
  {
    inteiro op = 0
    enquanto (op != 9) {
      cabecalho("FLIPERAMA PORTUGOS (8 JOGOS | GANHE XP!)")
      escreva("  1. Jogo da Forca (ASCII)         5. Quiz de TI (12 Perguntas)\n")
      escreva("  2. Jogo da Velha (2P / CPU Pro)  6. Jokenpô (ASCII)\n")
      escreva("  3. Par ou Ímpar                  7. Genius (Memória ASCII)\n")
      escreva("  4. Adivinhação (com Recorde)     8. PortuQuest (RPG de Turnos)\n")
      escreva("  9. Voltar ao Terminal\n")
      escreva("Escolha: ") leia(op)

      escolha (op) {
        caso 1: jogo_forca() pare
        caso 2: jogo_velha() pare
        caso 3: jogo_par_impar() pare
        caso 4: jogo_adivinhacao() pare
        caso 5: jogo_quiz() pare
        caso 6: jogo_jokenpo() pare
        caso 7: jogo_genius() pare
        caso 8: jogo_rpg() pare
        caso 9: escreva("\nSaindo do fliperama...\n") pausa_ms(400) pare
        caso contrario: escreva("\n[X] Opção inválida!\n") pausa_ms(800)
      }
    }
  }

  funcao desenhar_forca(inteiro tentativas)
  {
    escreva("   ┌─────┐\n")
    escreva("   │     │\n")
    se (tentativas <= 5) { escreva("   │     O\n") } senao { escreva("   │\n") }
    se (tentativas == 4) { escreva("   │     │\n") }
    senao se (tentativas == 3) { escreva("   │    /│\n") }
    senao se (tentativas <= 2) { escreva("   │    /│\\\n") }
    senao { escreva("   │\n") }
    se (tentativas == 1) { escreva("   │    /\n") }
    senao se (tentativas == 0) { escreva("   │    / \\\n") }
    senao { escreva("   │\n") }
    escreva("  ═╧═════════\n\n")
  }

  funcao jogo_forca()
  {
    cadeia palavra = forca_palavras[u.sorteia(0, 19)]
    inteiro tam = txt.numero_caracteres(palavra), tentativas = 6
    cadeia revelada = "", usadas = "", letra = ""
    para (inteiro i = 0; i < tam; i++) { revelada = revelada + "_" }

    enquanto (tentativas > 0 e revelada != palavra) {
      cabecalho("JOGO DA FORCA")
      se (cheat_forca) { escreva("  [CHEAT] Palavra: ", palavra, "\n\n") }
      desenhar_forca(tentativas)
      escreva("  Palavra: ")
      para (inteiro i = 0; i < tam; i++) { escreva(txt.extrair_subtexto(revelada, i, i + 1), " ") }
      escreva("\n  Usadas:  ", usadas, "\n  Vidas:   ", tentativas, "/6\n\n")
      escreva("Letra: ") leia(letra)
      letra = txt.caixa_alta(aparar(letra))

      se (txt.numero_caracteres(letra) > 0) {
        cadeia l = txt.extrair_subtexto(letra, 0, 1)
        se (txt.posicao_texto(l, usadas, 0) == -1) {
          usadas = usadas + l + " "
          logico acertou = falso
          cadeia nova_r = ""
          para (inteiro i = 0; i < tam; i++) {
            cadeia cp = txt.extrair_subtexto(palavra, i, i + 1)
            cadeia cr = txt.extrair_subtexto(revelada, i, i + 1)
            se (cp == l) { nova_r = nova_r + l acertou = verdadeiro }
            senao { nova_r = nova_r + cr }
          }
          revelada = nova_r
          se (nao acertou) { tentativas-- }
        }
      }
    }

    cabecalho("FIM DA FORCA")
    desenhar_forca(tentativas)
    se (revelada == palavra) {
      ganhar_xp(40)
      escreva("  [+] PARABÉNS! Palavra: ", palavra, " (+40 XP!)\n")
    } senao {
      escreva("  [X] GAME OVER! A palavra era: ", palavra, "\n")
    }
    pausar()
  }

  funcao logico checar_vitoria_velha(cadeia tab[][], cadeia jog)
  {
    para (inteiro i = 0; i < 3; i++) {
      se (tab[i][0] == jog e tab[i][1] == jog e tab[i][2] == jog) { retorne verdadeiro }
      se (tab[0][i] == jog e tab[1][i] == jog e tab[2][i] == jog) { retorne verdadeiro }
    }
    se (tab[0][0] == jog e tab[1][1] == jog e tab[2][2] == jog) { retorne verdadeiro }
    se (tab[0][2] == jog e tab[1][1] == jog e tab[2][0] == jog) { retorne verdadeiro }
    retorne falso
  }

  funcao jogo_velha()
  {
    cabecalho("JOGO DA VELHA")
    inteiro modo
    escreva("  1. 2 Jogadores (Local)\n  2. 1 Jogador vs CPU Inteligente\nEscolha: ") leia(modo)

    cadeia tab[3][3]
    para (inteiro l = 0; l < 3; l++) { para (inteiro c = 0; c < 3; c++) { tab[l][c] = " " } }

    cadeia jogador = "X"
    inteiro jogadas = 0
    logico venceu = falso

    enquanto (jogadas < 9 e nao venceu) {
      cabecalho("JOGO DA VELHA")
      escreva("     0   1   2\n")
      escreva("  0  ", tab[0][0], " │ ", tab[0][1], " │ ", tab[0][2], "\n")
      escreva("    ───┼───┼───\n")
      escreva("  1  ", tab[1][0], " │ ", tab[1][1], " │ ", tab[1][2], "\n")
      escreva("    ───┼───┼───\n")
      escreva("  2  ", tab[2][0], " │ ", tab[2][1], " │ ", tab[2][2], "\n\n")

      inteiro lin = -1, col = -1
      se (modo == 2 e jogador == "O") {
        escreva("  CPU calculando jogada...\n")
        pausa_ms(500)
        // 1. Tenta vencer | 2. Tenta bloquear X | 3. Centro | 4. Aleatório
        para (inteiro l = 0; l < 3; l++) {
          para (inteiro c = 0; c < 3; c++) {
            se (tab[l][c] == " " e lin == -1) {
              tab[l][c] = "O"
              se (checar_vitoria_velha(tab, "O")) { lin = l col = c }
              tab[l][c] = " "
            }
          }
        }
        se (lin == -1) {
          para (inteiro l = 0; l < 3; l++) {
            para (inteiro c = 0; c < 3; c++) {
              se (tab[l][c] == " " e lin == -1) {
                tab[l][c] = "X"
                se (checar_vitoria_velha(tab, "X")) { lin = l col = c }
                tab[l][c] = " "
              }
            }
          }
        }
        se (lin == -1 e tab[1][1] == " ") { lin = 1 col = 1 }
        se (lin == -1) {
          faca { lin = u.sorteia(0, 2) col = u.sorteia(0, 2) } enquanto (tab[lin][col] != " ")
        }
      } senao {
        escreva("  Vez de [", jogador, "] | Linha (0-2): ") leia(lin)
        escreva("  Coluna (0-2): ") leia(col)
      }

      se (lin >= 0 e lin <= 2 e col >= 0 e col <= 2 e tab[lin][col] == " ") {
        tab[lin][col] = jogador
        jogadas++
        venceu = checar_vitoria_velha(tab, jogador)
        se (nao venceu) {
          se (jogador == "X") { jogador = "O" } senao { jogador = "X" }
        }
      } senao { escreva("[X] Inválido!\n") pausa_ms(600) }
    }

    cabecalho("RESULTADO - JOGO DA VELHA")
    escreva("     0   1   2\n")
    escreva("  0  ", tab[0][0], " │ ", tab[0][1], " │ ", tab[0][2], "\n")
    escreva("    ───┼───┼───\n")
    escreva("  1  ", tab[1][0], " │ ", tab[1][1], " │ ", tab[1][2], "\n")
    escreva("    ───┼───┼───\n")
    escreva("  2  ", tab[2][0], " │ ", tab[2][1], " │ ", tab[2][2], "\n\n")
    se (venceu) {
      escreva("  [+] Jogador [", jogador, "] VENCEU!")
      se (jogador == "X") { ganhar_xp(35) escreva(" (+35 XP)") }
      escreva("\n")
    } senao { escreva("  [=] EMPATE!\n") }
    pausar()
  }

  funcao jogo_par_impar()
  {
    cabecalho("PAR OU ÍMPAR")
    cadeia ej
    inteiro nj, npc, soma
    escreva("PAR (P) ou ÍMPAR (I): ") leia(ej)
    ej = txt.caixa_alta(ej)
    escreva("Seu número (0 a 10): ") leia(nj)
    npc = u.sorteia(0, 10)
    soma = nj + npc
    escreva("\n  Você: ", nj, " | CPU: ", npc, " | Soma: ", soma, "\n")
    se ((soma % 2 == 0 e (ej == "P" ou ej == "PAR")) ou (soma % 2 != 0 e (ej == "I" ou ej == "IMPAR"))) {
      ganhar_xp(15) escreva("  [+] VOCÊ VENCEU! (+15 XP)\n")
    } senao { escreva("  [X] CPU VENCEU!\n") }
    pausar()
  }

  funcao jogo_adivinhacao()
  {
    cabecalho("ADIVINHAÇÃO DE NÚMEROS")
    se (recorde_adivinhacao < 999) { escreva("  Recorde da sessão: ", recorde_adivinhacao, " tentativas\n\n") }
    inteiro dif, lim = 100
    escreva("  1. Fácil (1-50)   2. Médio (1-100)   3. Difícil (1-500)\nEscolha: ") leia(dif)
    se (dif == 1) { lim = 50 } senao se (dif == 3) { lim = 500 }

    inteiro seg = u.sorteia(1, lim), palp = 0, tent = 0
    escreva("\nAdivinhe o número entre 1 e ", lim, "!\n\n")
    enquanto (palp != seg) {
      escreva("Palpite: ") leia(palp) tent++
      se (palp < seg) { escreva(" -> É MAIOR!\n") }
      senao se (palp > seg) { escreva(" -> É MENOR!\n") }
    }
    se (tent < recorde_adivinhacao) { recorde_adivinhacao = tent escreva("\n  [★] NOVO RECORDE!\n") }
    ganhar_xp(25)
    escreva("  [+] Acertou ", seg, " em ", tent, " tentativas! (+25 XP)\n")
    pausar()
  }

  funcao jogo_quiz()
  {
    inteiro pts = 0
    para (inteiro i = 0; i < total_bd_quiz; i++) {
      cabecalho("QUIZ DE TI (" + (i + 1) + "/" + total_bd_quiz + ")")
      escreva("  ", quiz_perguntas[i], "\n\n")
      se (cheat_quiz) { escreva("  [CHEAT: Opção ", quiz_gabarito[i], "]\n\n") }
      escreva("  ", quiz_opcoes[i][0], "\n  ", quiz_opcoes[i][1], "\n  ", quiz_opcoes[i][2], "\n\n")
      inteiro r
      escreva("Resposta (1-3): ") leia(r)
      se (r == quiz_gabarito[i]) { escreva("\n  [+] Correto!\n") pts++ }
      senao { escreva("\n  [X] Errado! Era a opção ", quiz_gabarito[i], ".\n") }
      pausa_ms(850)
    }

    cadeia nota = "D"
    se (pts == total_bd_quiz) { nota = "S (PERFEITO!)" }
    senao se (pts >= 10) { nota = "A (Excelente)" }
    senao se (pts >= 7) { nota = "B (Bom)" }
    senao se (pts >= 5) { nota = "C (Regular)" }

    inteiro xp_ganho = pts * 10
    ganhar_xp(xp_ganho)
    cabecalho("BOLETIM DO QUIZ DE TI")
    escreva("  Acertos: ", pts, "/", total_bd_quiz, "\n")
    escreva("  Nota:    ", nota, "\n")
    escreva("  XP Ganho: +", xp_ganho, " XP\n")
    pausar()
  }

  funcao jogo_jokenpo()
  {
    inteiro op = 0, pj = 0, pcpu = 0
    cadeia nomes[4] = {"", "PEDRA (●)", "PAPEL (■)", "TESOURA (✂)"}

    enquanto (op != 4) {
      cabecalho("JOKENPÔ | VOCÊ " + pj + " x " + pcpu + " CPU")
      escreva("  1. Pedra (●)   2. Papel (■)   3. Tesoura (✂)   4. Sair\nJogada: ") leia(op)
      se (op >= 1 e op <= 3) {
        inteiro cpu = u.sorteia(1, 3)
        escreva("\n  Você: ", nomes[op], "   VS   CPU: ", nomes[cpu], "\n\n")
        se (op == cpu) { escreva("  [=] EMPATE!\n") }
        senao se ((op == 1 e cpu == 3) ou (op == 2 e cpu == 1) ou (op == 3 e cpu == 2)) {
          pj++ ganhar_xp(10) escreva("  [+] VOCÊ VENCEU! (+10 XP)\n")
        } senao { pcpu++ escreva("  [X] CPU VENCEU!\n") }
        pausa_ms(1100)
      }
    }
  }

  funcao jogo_genius()
  {
    cadeia seq = ""
    inteiro rodada = 1
    logico ativo = verdadeiro

    enquanto (ativo e rodada <= 12) {
      seq = seq + u.sorteia(1, 4)
      cabecalho("GENIUS - MEMÓRIA ASCII | RODADA " + rodada)
      escreva("  Memorize a sequência de números (1 a 4):\n\n")
      escreva("      ╔════════════════════════════╗\n")
      escreva("      ║   ", seq, "\n")
      escreva("      ╚════════════════════════════╝\n")
      u.aguarde(1400 + (rodada * 250))

      cabecalho("GENIUS - SUA VEZ | RODADA " + rodada)
      se (cheat_genius) { escreva("  [CHEAT] Sequência: ", seq, "\n\n") }
      cadeia resp
      escreva("  Digite a sequência exata (sem espaços): ") leia(resp)

      se (aparar(resp) == seq) {
        ganhar_xp(15)
        escreva("\n  [+] PERFEITO! Avançando para a rodada ", rodada + 1, "... (+15 XP)\n")
        rodada++
        pausa_ms(900)
      } senao {
        escreva("\n  [X] ERROU! A sequência correta era: ", seq, "\n")
        escreva("  Você chegou até a rodada ", rodada, "!\n")
        ativo = falso
        pausar()
      }
    }

    se (ativo) {
      ganhar_xp(100)
      escreva("\n  [★] INCRÍVEL! Você zerou o Genius (12 rodadas)! (+100 XP)\n")
      pausar()
    }
  }

  funcao jogo_rpg()
  {
    inteiro hp_h = 100, cafes = 3, fase = 0
    cadeia monstros[4] = {"Bug Gigante", "Vírus Troiano", "Firewall Sombrio", "CHEFE: Kernel Corrompido"}
    inteiro hps_m[4]   = {70, 95, 115, 150}

    enquanto (fase < 4 e hp_h > 0) {
      inteiro hp_m = hps_m[fase]

      enquanto (hp_h > 0 e hp_m > 0) {
        cabecalho("PORTUQUEST RPG | FASE " + (fase + 1) + "/4")
        escreva("  HERÓI:   ", usuario_logado, " | HP: ", hp_h, "/100 | Cafés (Cura): ", cafes, "\n")
        escreva("  INIMIGO: ", monstros[fase], " | HP: ", hp_m, "/", hps_m[fase], "\n")
        linha_meio()
        escreva("  [1] Ataque Básico (15-24 dano)\n")
        escreva("  [2] Compilar Crítico (0 ou 42 dano - Arriscado)\n")
        escreva("  [3] Beber Café (+40 HP)\n")
        escreva("  [4] Retirar-se da Dungeon\n")
        inteiro acao
        escreva("Ação: ") leia(acao)

        se (acao == 1) {
          inteiro d = u.sorteia(15, 24)
          hp_m = hp_m - d
          escreva("\n  [+] Você causou ", d, " de dano!\n")
        } senao se (acao == 2) {
          se (u.sorteia(1, 100) <= 60) {
            hp_m = hp_m - 42 escreva("\n  [!] ACERTO CRÍTICO! 42 de dano!\n")
          } senao { escreva("\n  [X] Erro de sintaxe! O golpe falhou!\n") }
        } senao se (acao == 3) {
          se (cafes > 0) {
            cafes-- hp_h = hp_h + 40
            se (hp_h > 100) { hp_h = 100 }
            escreva("\n  [+] Café recarregou suas energias!\n")
          } senao { escreva("\n  [X] Sem cafés!\n") }
        } senao se (acao == 4) {
          escreva("\n  Você escapou da masmorra.\n") pausa_ms(800) retorne
        }

        se (hp_m > 0) {
          inteiro dm = u.sorteia(8 + (fase * 2), 16 + (fase * 4))
          hp_h = hp_h - dm
          escreva("  [!] ", monstros[fase], " atacou causando ", dm, " de dano!\n")
        }
        pausa_ms(1000)
      }

      se (hp_h > 0) {
        inteiro xp_fase = 40 + (fase * 25)
        ganhar_xp(xp_fase)
        cafes++
        hp_h = hp_h + 25
        se (hp_h > 100) { hp_h = 100 }
        escreva("\n  [+] ", monstros[fase], " derrotado! (+", xp_fase, " XP | +1 Café | +25 HP)\n")
        fase++
        pausa_ms(1400)
      }
    }

    cabecalho("FIM DA AVENTURA - PORTUQUEST")
    se (hp_h > 0) {
      ganhar_xp(100)
      escreva("  [★] VITÓRIA LENDÁRIA! Você salvou o PortugOS do Kernel Corrompido! (+100 XP Bônus)\n")
    } senao {
      escreva("  [X] DERROTA! Você caiu na fase ", fase + 1, ".\n")
    }
    pausar()
  }
}
