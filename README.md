# Modo Prova – Bloqueio de sites via arquivo HOSTS (Windows)

Ferramentas para laboratórios de informática: montar a lista de sites bloqueados, aplicá-la em **uma ou várias máquinas** durante a prova e **restaurar o `hosts` exatamente como estava**.

## 🔗 Gerador de lista online

**https://rubenbruno89.github.io/hosts_modo_prova/**

## Novidades desta versão

- **Novo `psexec_modo_prova.bat`:** ativa ou restaura o modo prova em **todas as máquinas do laboratório a partir de uma só**, usando o PsExec. Mostra `[OK]`, `[FALHA]` ou `[OFFLINE]` por máquina, gera log e uma lista das máquinas com problema para repetir.
- **`hosts_modo_prova.bat` corrigido:** não usa mais `pause` quando recebe argumento (`ativar`/`restaurar`), o que travaria a execução remota. Agora também devolve código de saída `1` em caso de erro.
- **Gerador (HTML):** adicionar sites um a um, importar TXT, organizar por categoria, remover duplicados e baixar o `hosts_prova.txt`.

## Arquivos do projeto

| Arquivo | Para que serve | Onde roda |
|---|---|---|
| Gerador (site / `gerador_hosts_prova.html`) | Cria o `hosts_prova.txt` | Navegador |
| `hosts_prova.txt` | Lista de bloqueios (`0.0.0.0 dominio`) | Gerado pelo site |
| `hosts_modo_prova.bat` | Ativa e restaura o hosts **na própria máquina** | Cada computador |
| `psexec_modo_prova.bat` | Dispara o `hosts_modo_prova.bat` **em várias máquinas** | Máquina do técnico |
| `maquinas.txt` | Lista das máquinas do laboratório (um nome/IP por linha) | Máquina do técnico |
| `psexec.exe` | Ferramenta Sysinternals da Microsoft | Máquina do técnico |

## Como tudo se encaixa

```
[Gerador online] ──baixa──> hosts_prova.txt
                                │
                    (pasta de rede \\SERVIDOR\scripts)
                    hosts_modo_prova.bat + hosts_prova.txt
                                │
   psexec_modo_prova.bat ──PsExec──> cada máquina executa o hosts_modo_prova.bat
   (ativar / restaurar)              1) faz backup do hosts   2) aplica os bloqueios
                                     3) limpa o cache DNS     4) restaura depois
```

---

# 📘 Tutorial passo a passo

## Parte 1 – Criar a lista de bloqueios

1. Abra o gerador: https://rubenbruno89.github.io/hosts_modo_prova/
2. Adicione sites de duas formas:
   - **Um a um:** digite o site (ou cole a URL inteira), escolha a categoria e clique em **Adicionar**.
   - **Por arquivo:** em *Importar lista*, escolha um ou mais `.txt` (um site por linha, ou um hosts já pronto), ou cole o texto e clique em **Importar texto colado**.
3. Deixe marcada a opção **adicionar também a versão www.** (o `hosts` não aceita curingas).
4. Confira a lista organizada. Use o filtro para buscar e o **×** para remover sites.
5. Clique em **Baixar hosts_prova.txt**.

> Dica: importe o seu `hosts_prova.txt` antigo para continuar de onde parou. As categorias são recriadas automaticamente quando o arquivo tem cabeçalhos `# ===== / # NOME / # =====`.

## Parte 2 – Preparar a pasta de rede

1. No servidor, crie uma pasta, por exemplo `\\SERVIDOR\scripts`.
2. Copie para ela:
   - `hosts_modo_prova.bat`
   - `hosts_prova.txt`
3. Dê permissão de **leitura** ao grupo **Computadores do Domínio** (o script roda como SYSTEM nas máquinas).

## Parte 3 – Preparar a máquina do técnico

1. Baixe o **PsExec**: https://learn.microsoft.com/sysinternals/downloads/psexec
2. Crie uma pasta (ex.: `C:\ModoProva`) e coloque nela:
   - `psexec.exe`
   - `psexec_modo_prova.bat`
3. Abra o `psexec_modo_prova.bat` no Bloco de Notas e edite a configuração:

```bat
set "PSEXEC=psexec.exe"
set "LISTA=%~dp0maquinas.txt"
set "REMOTO=\\SERVIDOR\scripts\hosts_modo_prova.bat"
set "CRED="
```

   - `REMOTO`: caminho de rede do `hosts_modo_prova.bat`.
   - `CRED` (opcional): ex. `set "CRED=-u DOMINIO\admin"` (a senha será pedida).
4. Crie o `maquinas.txt` na mesma pasta (se não criar, o script gera um exemplo na primeira execução):

```
# Laboratório 1
LAB-PC01
LAB-PC02
LAB-PC03
192.168.0.50
```

Linhas começando com `#` são ignoradas.

## Parte 4 – Antes da prova: ativar

1. Abra o **Prompt de Comando como administrador** (do domínio ou das máquinas).
2. Vá até a pasta e rode:

```cmd
cd C:\ModoProva
psexec_modo_prova.bat ativar
```

3. Acompanhe o resultado:

```
[OK]      LAB-PC01
[OK]      LAB-PC02
[OFFLINE] LAB-PC03
------------------------------------------
 Total: 3   OK: 2   Falha: 0   Offline: 1
------------------------------------------
```

4. Máquinas com problema ficam em `maquinas_com_falha.txt`. Copie esse arquivo por cima do `maquinas.txt` e rode de novo só para elas.
5. Avise que os navegadores precisam ser **reiniciados** (o Chrome e o Edge guardam DNS em cache).

## Parte 5 – Conferir

Rode o script sem argumentos para abrir o menu e escolha **[3] Verificar**:

```
[MODO PROVA]  LAB-PC01
[MODO PROVA]  LAB-PC02
[OFFLINE]     LAB-PC03
```

`[MODO PROVA]` indica que o bloqueio está ativo. Na opção **[4]** você testa só a conexão (ping) com a lista.

## Parte 6 – Depois da prova: restaurar

```cmd
psexec_modo_prova.bat restaurar
```

Cada máquina volta o `hosts` como estava antes. Se o backup não existir, é gravado o hosts padrão da Microsoft. Confirme com **[3] Verificar**: todas devem aparecer como `[NORMAL]`.

---

## Referência rápida de comandos

| Objetivo | Comando |
|---|---|
| Abrir o menu | `psexec_modo_prova.bat` |
| Ativar em todas | `psexec_modo_prova.bat ativar` |
| Restaurar em todas | `psexec_modo_prova.bat restaurar` |
| Ativar só na máquina local | `hosts_modo_prova.bat ativar` (como administrador) |
| Restaurar só na máquina local | `hosts_modo_prova.bat restaurar` (como administrador) |
| PsExec manual, uma máquina | `psexec \\LAB-PC01 -s -h cmd /c "\\SERVIDOR\scripts\hosts_modo_prova.bat ativar"` |
| PsExec manual, lista | `psexec @maquinas.txt -s -h cmd /c "\\SERVIDOR\scripts\hosts_modo_prova.bat restaurar"` |

## Onde ficam os arquivos gerados

| Item | Caminho |
|---|---|
| Hosts do Windows | `C:\Windows\System32\drivers\etc\hosts` |
| Backup do original (em cada máquina) | `C:\Windows\System32\drivers\etc\hosts.original_backup` |
| Log local de cada máquina | `hosts_modo_prova.log` (na pasta do script) |
| Log do técnico | `psexec_modo_prova.log` |
| Máquinas com falha | `maquinas_com_falha.txt` |

## Alternativas ao PsExec

- **GPO (domínio):** tarefa agendada que roda `hosts_modo_prova.bat ativar` e `restaurar` nos horários da prova. Funciona mesmo com máquina desligada no momento (aplica ao ligar).
- **PowerShell Remoting:** `Invoke-Command -ComputerName (Get-Content .\maquinas.txt) -ScriptBlock { & "\\SERVIDOR\scripts\hosts_modo_prova.bat" ativar }`
- **Veyon:** função "executar programa" em todos os computadores selecionados.

## Cuidados

- Reinicie os navegadores após ativar ou restaurar. Se o **DNS seguro (DoH)** estiver ligado, o navegador pode ignorar o `hosts`; desative por política (GPO).
- Revise a lista antes da prova: bloquear `google.com`, `gmail.com`, `docs.google.com`, `zoom.us`, `meet.google.com`, GeoGebra ou Desmos pode atrapalhar provas que dependam deles.
- Não hospede os scripts em `github.com` ou `raw.githubusercontent.com` se esses domínios estiverem na lista de bloqueios. Use a pasta de rede.
- Não apague o `hosts.original_backup` enquanto o modo prova estiver ativo.
- Teste primeiro em 2 ou 3 máquinas antes de usar a lista completa.
- Se a sua conta não tiver permissão nas máquinas, use `CRED` ou abra o prompt com `runas /user:DOMINIO\admin cmd`.
- Alguns antivírus bloqueiam a escrita no `hosts`; crie uma exceção se necessário.

## Solução de problemas

| Sintoma | Causa provável / solução |
|---|---|
| `psexec.exe nao encontrado` | Coloque o PsExec na mesma pasta do script ou no PATH |
| `[OFFLINE]` | Máquina desligada, nome errado ou ICMP (ping) bloqueado no firewall |
| `[FALHA]` em todas | Permissão na pasta de rede (dê leitura a **Computadores do Domínio**), caminho `REMOTO` errado ou conta sem direitos |
| `[FALHA]` em algumas | Firewall (SMB 445 / compartilhamento `ADMIN$`) ou antivírus; rode de novo para a lista de falhas |
| "Acesso negado" | Abra o prompt como administrador ou use `CRED` |
| Site continua abrindo | Reinicie o navegador, rode `ipconfig /flushdns` e verifique o DoH |
| Execução fica travada em uma máquina | Use a versão corrigida do `hosts_modo_prova.bat` (sem `pause` em modo remoto) |
| Hosts continua bloqueado após restaurar | Rode `restaurar` de novo; sem backup, o script grava o hosts padrão |
| `[NORMAL]` logo após ativar | Ativação falhou naquela máquina; veja `maquinas_com_falha.txt` e o log |
