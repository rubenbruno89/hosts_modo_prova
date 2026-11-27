# Modo Prova – Bloqueio de sites via arquivo HOSTS (Windows)

Conjunto de duas ferramentas para laboratórios de informática:

1. **Gerador de `hosts_prova.txt`** (site em HTML): monta e organiza a lista de sites bloqueados.
2. **`hosts_modo_prova.bat`**: aplica essa lista no Windows (modo prova) e depois restaura o arquivo `hosts` exatamente como estava.

## 🔗 Acesse o gerador

**https://rubenbruno89.github.io/hosts_modo_prova/**

## Visão geral do fluxo

```
[Gerador online] --baixa--> hosts_prova.txt --(mesma pasta)--> hosts_modo_prova.bat
                                                                   |
                                          1) ATIVAR   -> aplica os bloqueios
                                          2) RESTAURAR -> volta ao hosts original
```

## Arquivos

| Arquivo | Descrição |
|---|---|
| `index.html` / `gerador_hosts_prova.html` | Gerador do `hosts_prova.txt` |
| `hosts_modo_prova.bat` | Script que ativa e restaura o hosts |
| `hosts_prova.txt` | Lista de bloqueios gerada pelo site (formato `0.0.0.0 dominio`) |

---

## 1. Gerador de hosts_prova.txt

Abra o link acima (ou o arquivo HTML no navegador). Não precisa instalar nada.

### O que ele faz

- **Adicionar um site:** aceita domínio ou URL completa (`https://www.site.com/pagina` vira `site.com`), com escolha de categoria.
- **Importar TXT:** aceita um ou vários arquivos `.txt`, ou texto colado. Entende lista simples (um site por linha) e também um hosts já pronto (`0.0.0.0 site.com`).
- **Recriar categorias:** se o TXT tiver cabeçalhos no formato `# ===== / # NOME / # =====`, as categorias são recriadas automaticamente.
- **Organizar:** remove duplicados, separa por categoria e mostra a contagem total.
- **Versão www:** opção de adicionar automaticamente `www.dominio.com` junto com `dominio.com`.
- **Editar a lista:** filtro de busca, remoção de sites individuais e de categorias inteiras, e criação de novas categorias.
- **Gerar:** botão **Baixar hosts_prova.txt**, além de **Copiar** e **Ver prévia**.

### Passo a passo

1. Abra o gerador.
2. Adicione sites um a um **ou** importe a sua lista em TXT.
3. Confira a lista organizada e remova o que não quiser.
4. Clique em **Baixar hosts_prova.txt**.
5. Coloque o arquivo baixado na mesma pasta do `hosts_modo_prova.bat`.

> A lista fica salva no navegador (localStorage). Cada navegador/computador guarda a sua própria lista. Para levar para outra máquina, baixe o `hosts_prova.txt` e importe lá.

### Categorias iniciais

IA/Chatbots, Buscadores, Enciclopédias, Respostas/Tarefas, Matemática, Tradutores, Paráfrase/Redação por IA, Código/Programação, Blocos de notas/Pastebin, Armazenamento, E-mail, Redes sociais, Streaming, Jogos, Acesso remoto, Proxy, VPN, DNS/DoH e Outros.

---

## 2. hosts_modo_prova.bat

### Requisitos

- Windows 10/11
- Executar como **Administrador**
- `hosts_prova.txt` na **mesma pasta** do `.bat`

### Como usar

1. Clique com o botão direito em `hosts_modo_prova.bat` → **Executar como administrador**.
2. Escolha uma opção no menu:

```
 [1] ATIVAR   modo prova  (aplica os bloqueios)
 [2] RESTAURAR hosts original
 [3] Ver hosts atual
 [0] Sair
```

Uso automático, sem menu (GPO, Agendador de Tarefas, PsExec):

```bat
hosts_modo_prova.bat ativar
hosts_modo_prova.bat restaurar
```

### O que cada opção faz

**Ativar**
1. Confere se o `hosts_prova.txt` existe (se não existir, não altera nada).
2. Cria o backup `hosts.original_backup`, somente se ainda não existir. Assim, rodar "Ativar" duas vezes não sobrescreve o original.
3. Grava o conteúdo de `hosts_prova.txt` no `hosts`.
4. Executa `ipconfig /flushdns` e registra no log.

**Restaurar**
1. Se houver backup, copia-o de volta para o `hosts` e apaga o backup.
2. Se não houver backup, grava o **hosts padrão da Microsoft** (embutido no script).
3. Executa `ipconfig /flushdns` e registra no log.

### Onde ficam os arquivos

| Item | Caminho |
|---|---|
| Arquivo hosts | `C:\Windows\System32\drivers\etc\hosts` |
| Backup do original | `C:\Windows\System32\drivers\etc\hosts.original_backup` |
| Log | `hosts_modo_prova.log` (na pasta do script) |

### Agendamento (exemplo)

```bat
schtasks /create /tn "ModoProva_Ativar"    /tr "C:\scripts\hosts_modo_prova.bat ativar"    /sc once /st 07:00 /ru SYSTEM
schtasks /create /tn "ModoProva_Restaurar" /tr "C:\scripts\hosts_modo_prova.bat restaurar" /sc once /st 12:00 /ru SYSTEM
```

---

## Cuidados

- Depois de ativar ou restaurar, **reinicie os navegadores**. O Chrome e o Edge guardam DNS em cache próprio.
- Se o **DNS seguro (DoH)** estiver ligado no navegador, ele pode ignorar o `hosts`. Desative por política (GPO).
- Revise a lista antes da prova: bloquear `google.com`, `gmail.com`, `docs.google.com`, `zoom.us`, `meet.google.com`, GeoGebra ou Desmos pode atrapalhar provas que dependam deles.
- O `hosts` **não aceita curingas** (`*.site.com`): cada subdomínio precisa de uma linha própria (use a opção "www" do gerador).
- **Não apague** o `hosts.original_backup` enquanto o modo prova estiver ativo.
- Alguns antivírus bloqueiam a escrita no `hosts`; crie uma exceção se necessário.

## Solução de problemas

| Sintoma | Causa provável / solução |
|---|---|
| "Execute este arquivo como ADMINISTRADOR" | Abra novamente com botão direito → Executar como administrador |
| "Arquivo não encontrado: hosts_prova.txt" | O arquivo baixado do gerador não está na pasta do `.bat` |
| Site continua abrindo | Reinicie o navegador, rode `ipconfig /flushdns` e verifique o DoH |
| "Falha ao criar o backup" | Antivírus ou permissão; o hosts não foi alterado |
| Hosts continua bloqueado após restaurar | Rode "Restaurar" de novo; sem backup, ele grava o hosts padrão |
| Botão de download não aparece no gerador | Use **Copiar** ou **Ver prévia** e salve como `hosts_prova.txt` |
