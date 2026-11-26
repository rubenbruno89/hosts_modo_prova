# hosts_modo_prova.bat

Script em batch para **ativar** o bloqueio de sites (modo prova) no arquivo `hosts` do Windows e **restaurar** o arquivo exatamente como estava antes.

## Arquivos necessários

Coloque os dois arquivos na **mesma pasta**:

| Arquivo | Descrição |
|---|---|
| `hosts_modo_prova.bat` | O script |
| `hosts_prova.txt` | Lista de bloqueios (formato `0.0.0.0 dominio`), fornecida por você |

## Requisitos

- Windows 10/11
- Executar como **Administrador** (o script verifica e avisa se não estiver)

## Como usar

1. Clique com o botão direito em `hosts_modo_prova.bat` → **Executar como administrador**.
2. Escolha uma opção no menu:

```
==========================================
   MODO PROVA - ARQUIVO HOSTS
==========================================

 Situacao: hosts normal (sem backup pendente)

 [1] ATIVAR   modo prova  (aplica os bloqueios)
 [2] RESTAURAR hosts original
 [3] Ver hosts atual
 [0] Sair
```

O menu mostra a situação atual: **MODO PROVA ATIVO** quando existe um backup pendente e **hosts normal** quando não existe.

### Uso sem menu (automático)

```bat
hosts_modo_prova.bat ativar
hosts_modo_prova.bat restaurar
```

Útil para GPO, Agendador de Tarefas ou PsExec.

## O que cada opção faz

### 1. Ativar
1. Verifica se o `hosts_prova.txt` existe. Se não existir, aborta sem alterar nada.
2. Cria o backup `hosts.original_backup`, **somente se ele ainda não existir**. Isso evita sobrescrever o original com o arquivo já bloqueado caso você rode "Ativar" duas vezes.
3. Remove atributos somente leitura/sistema/oculto do `hosts`.
4. Grava o conteúdo de `hosts_prova.txt` no `hosts`.
5. Executa `ipconfig /flushdns`.
6. Registra a ação no log.

### 2. Restaurar
1. Se o backup existir, copia-o de volta para o `hosts` e apaga o backup.
2. Se o backup **não** existir, grava o **hosts padrão da Microsoft** (embutido no script).
3. Executa `ipconfig /flushdns`.
4. Registra a ação no log.

### 3. Ver hosts atual
Exibe o conteúdo do `hosts` na tela, página por página.

## Onde ficam os arquivos gerados

| Item | Caminho |
|---|---|
| Arquivo hosts | `C:\Windows\System32\drivers\etc\hosts` |
| Backup do original | `C:\Windows\System32\drivers\etc\hosts.original_backup` |
| Log | `hosts_modo_prova.log` (na pasta do script) |

Exemplo de log:

```
26/11/2026 07:00:12,45 - ATIVADO
26/11/2026 12:05:40,10 - RESTAURADO
```

## Agendamento (exemplo)

```bat
schtasks /create /tn "ModoProva_Ativar"    /tr "C:\scripts\hosts_modo_prova.bat ativar"    /sc once /st 07:00 /ru SYSTEM
schtasks /create /tn "ModoProva_Restaurar" /tr "C:\scripts\hosts_modo_prova.bat restaurar" /sc once /st 12:00 /ru SYSTEM
```

## Cuidados

- Depois de ativar ou restaurar, **reinicie os navegadores**. O Chrome e o Edge guardam DNS em cache próprio.
- Se o **DNS seguro (DoH)** estiver ligado no navegador, ele pode ignorar o `hosts`. Desative por política (GPO).
- A lista de exemplo bloqueia `google.com`, `gmail.com`, `docs.google.com`, `zoom.us` e `meet.google.com`. Revise antes de usar se a prova depender deles.
- O `hosts` **não aceita curingas** (`*.site.com`): cada subdomínio precisa de uma linha própria.
- Alguns antivírus bloqueiam a escrita no `hosts`. Se necessário, crie uma exceção.
- **Não apague** o `hosts.original_backup` enquanto o modo prova estiver ativo. Sem ele, a restauração grava o hosts padrão do Windows, o que perde entradas personalizadas que a máquina tivesse.

## Solução de problemas

| Sintoma | Causa provável / solução |
|---|---|
| "Execute este arquivo como ADMINISTRADOR" | Abra novamente com botão direito → Executar como administrador |
| "Arquivo não encontrado: hosts_prova.txt" | O arquivo de bloqueios não está na mesma pasta do `.bat` |
| Site continua abrindo | Reinicie o navegador, rode `ipconfig /flushdns` e verifique o DoH |
| "Falha ao criar o backup" | Antivírus ou permissão bloqueando; o hosts não foi alterado |
| Hosts continua bloqueado após restaurar | Rode "Restaurar" de novo; sem backup, ele grava o hosts padrão |
