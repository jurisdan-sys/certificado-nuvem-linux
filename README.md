# Certificado em nuvem no Linux Mint (RemoteID/Certisign) para o e-SAJ

Instala e configura o certificado **em nuvem da Certisign (RemoteID)** no Linux Mint, para entrar no **e-SAJ** pelo **Chrome** e pelo **Firefox**. Serve também para um PC recém-formatado.

**Funcionou em:** Linux Mint 22.3 de 64 bits, e-SAJ do TJSP, Chrome e Firefox 161, em 01/12/2026. Atualizado em 04/12/2026 com as correções de [Defeitos conhecidos](#defeitos-conhecidos). Outros sistemas e tribunais não foram testados.

> ⚠️ **Leia antes de usar**
> - O RemoteID para Linux **não é oficial da Certisign**, segundo o autor. O RemoteID recebe **a senha da sua conta**. Use por sua conta e risco.
> - O Âncora tem acesso amplo ao seu usuário (perfis dos navegadores e comandos fora do Flatpak).
> - **Tem token físico (pendrive)? Tire da USB antes de começar e não coloque durante o processo.** Outra janela pode pedir o PIN dele, e errar algumas vezes **bloqueia o token**.
> - Só digite senha ou código depois de conferir **de qual programa é a janela**. Se a janela disser **"Desbloquear dispositivo de segurança"** ou tiver o nome de um token, **cancele**.
> - O RemoteID pode parar de funcionar se a Certisign mudar o serviço.
> - Cada pessoa usa **a própria conta**. Nunca compartilhe senha, PIN ou e-Token, nem mande prints com esses dados.

## O que você precisa ter
- O **e-mail e a senha da conta RemoteID** (a mesma conta que o Desktop ID do Windows usa). **Não é o PIN nem o e-Token.**
- O **celular** com o aplicativo da Certisign que mostra o **e-Token**. O programa chama esse código de **OTP**: é a mesma coisa.
- A **senha do computador**.
- Internet e uns 4 GB livres.

O certificado fica na nuvem: formatar o PC não o apaga.

## Passo 1: instalar os programas
1. No GitHub, clique em **Code → Download ZIP**. No gerenciador de arquivos, clique com o botão direito no ZIP e extraia.
2. Entre na pasta até ver o arquivo `instalar.sh`. Clique com o botão direito num espaço vazio → **Abrir no terminal**.
3. Rode e, se pedir, digite a **senha do computador** (ela não aparece enquanto você digita):
```bash
bash instalar.sh
```
Espere aparecer **PROGRAMAS INSTALADOS**.

O instalador coloca, nas versões que funcionaram:
- os pacotes do Mint que faltarem (`apt-get`);
- a base GNOME: arquivos que o Âncora usa para abrir, baixados do Flathub (a loja de programas do Flatpak). Ela também fica congelada quando só o Âncora a usa;
- o **Âncora 0.1.0** e o **RemoteID 0.4.0**, pelas cópias deste projeto, **sem atualização automática**;
- o **programa** Web Signer 2.15.0, do site oficial da Softplan;
- três ajustes, explicados em [Defeitos conhecidos](#defeitos-conhecidos): assinatura, vídeo e limpeza da autorização vencida;
- os ícones **Âncora** e **Âncora encerrar** no menu **Escritório**. O Âncora não abre sozinho ao ligar o PC.

## Passo 2: abrir cada navegador uma vez
O Firefox já vem no Mint. Se quiser usar o Chrome e ele não estiver instalado, rode um comando de cada vez:
```bash
curl -fL -o /tmp/chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
```
```bash
sudo apt-get install -y /tmp/chrome.deb
```
Abra o Chrome e o Firefox uma vez, para criar os perfis, e depois **feche os dois** (Firefox: **Ctrl+Q**).

## Passo 3: entrar na conta
1. Abra **Menu → Escritório → Âncora**.
2. Em **Extensões**, na linha **RemoteID / Certisign**, clique no **botão cinza RemoteID**. A chave azul dessa linha fica **ligada**.
3. Na janela do RemoteID, entre com o **e-mail e a senha da conta RemoteID**. Se o Mint pedir a senha do **chaveiro**, é a senha do computador.
4. Deve aparecer um cartão azul com seu nome e a validade. O cadeado **"PIN e OTP"** indica que a próxima assinatura vai pedir autorização.

## Passo 4: ligar os navegadores no Âncora
Com os navegadores **fechados**, em **Navegadores do sistema** na janela do Âncora, deixe **ligadas** as chaves **Firefox** e **Chromium, Chrome, Brave e outros**.

Pode fechar a janela do Âncora: o serviço continua ligado.

## Passo 5: instalar a extensão Web Signer em cada navegador
O Web Signer tem **duas partes**: o programa (já instalado no passo 1) e a **extensão**. As duas são necessárias.

**No Chrome:** abra o link abaixo e clique em **Usar no Chrome → Adicionar extensão**. Confira se o desenvolvedor é **Softplan**.

https://chromewebstore.google.com/detail/bbafmabaelnnkondpfpjmdklbmfnbmol

**No Firefox:** abra o link oficial da Softplan abaixo **no Firefox** e autorize a instalação (**Continuar → Adicionar**).

https://websigner.softplan.com.br/firefox-extensions/2_18_4

## Passo 6: colar o caminho do certificado no Web Signer (no Chrome E no Firefox)
Faça em **cada navegador** que for usar: cada um tem a própria configuração.

1. **Primeiro, copie este caminho** (antes de abrir a janelinha do Web Signer):
   ```
   /usr/lib/x86_64-linux-gnu/p11-kit-proxy.so
   ```
2. Ache o ícone do **Web Signer** na parte de cima do navegador:
   - **Firefox:** pode estar **solto na barra**, à direita do endereço. Passe o mouse: aparece **"Web Signer options"**. Se faltar espaço, procure em **»**. Se não estiver lá, clique na **peça de quebra-cabeça**.
   - **Chrome:** clique na **peça de quebra-cabeça** e em **Web Signer**, ou no ícone solto na barra.
3. Na janelinha, clique na aba **Cripto Dispositivos** (o nome pode aparecer cortado, com uma engrenagem).
4. Desça até **Opções personalizadas**.
5. Clique no campo **"Nome do arquivo .so (com extensão)"**, cole com **Ctrl+V** e clique logo no **+** ao lado, com a janelinha ainda aberta.
6. **Confira se salvou:** o campo fica vazio, e o caminho aparece **na lista acima dele, com uma lixeira ao lado**. A lixeira serve para apagar o caminho.
7. **Repita tudo no outro navegador.**
8. Feche os navegadores por completo (Firefox: **Ctrl+Q**) e abra de novo, **com o Âncora ligado**.

## Passo 7: conferir
Na pasta do projeto:
```bash
bash instalar.sh --conferir
```
Tem que mostrar **"OK: a chave da nuvem foi aceita"** e terminar com **"Tudo certo."** Isso não assina nada nem pede senha. A lista do Web Signer com a lixeira (passo 6) precisa ser conferida em cada navegador.

## Passo 8: entrar no e-SAJ
1. Com o Âncora ligado, abra https://esaj.tjsp.jus.br/sajcas/login e clique na aba **Certificado digital**.
2. Clique no **botão azul de atualizar**, ao lado do campo **Certificado**. Se o Web Signer pedir autorização para o site, confira se o endereço é **esaj.tjsp.jus.br** e permita.
3. Escolha **seu certificado da nuvem** (confira a validade, a mesma do cartão do RemoteID) e clique em **Entrar**.
4. Uma janela do **RemoteID** pede o **OTP**. Abra o aplicativo da Certisign no celular, veja o **e-Token**, digite o código e confirme.

## Uso no dia a dia
1. Ao ligar o PC, abra **Menu → Escritório → Âncora** e depois o navegador.
2. Entre no e-SAJ e digite o e-Token quando a janela do RemoteID pedir. Se passar mais de 15 minutos sem assinar, ele pede o e-Token de novo: é normal.
3. Para desligar, use **Âncora encerrar**. Quando ligar o Âncora de novo, feche os navegadores e abra outra vez.
4. Depois de atualizar o Mint, reinicie o PC. Não precisa rodar o instalador de novo.
5. Se algo parar de funcionar, na pasta do projeto rode:
```bash
bash instalar.sh --conferir
```
   e siga o que aparecer em **FALTA**.

## Defeitos conhecidos
O instalador já corrige os quatro abaixo. Rodar `bash instalar.sh` de novo aplica as correções num PC instalado antes de 04/12/2026.

- **Assinatura recusada depois de atualizar o Mint.** O navegador e o Âncora conversam por um "tradutor", o p11-kit. Se as duas pontas tiverem versões diferentes, o e-SAJ recusa a assinatura. O instalador faz o Âncora usar o p11-kit do próprio Mint, então as duas pontas ficam sempre iguais.
- **Janela do Âncora não abre depois de atualizar o driver da placa de vídeo NVIDIA.** O instalador faz o Âncora desenhar a janela sem a placa de vídeo.
- **Assinatura falha depois de mais de 24 horas sem usar.** É um defeito do RemoteID (existe na 0.4.0 e na 0.5.3): ele reenvia uma autorização vencida e não pede o e-Token. O instalador liga uma limpeza automática, ao entrar no computador e a cada hora, que apaga autorizações com mais de 15 minutos. Por isso o e-Token é pedido de novo depois desse tempo.
- **Atualizações da base GNOME.** O instalador antigo voltava a base para a versão de 01/12. Agora ele não mexe numa base já instalada. Os ajustes acima tiram do Âncora as duas peças da base que já quebraram a assinatura e a janela (p11-kit e vídeo).

## O que tem neste projeto
| Arquivo ou pasta | Para quê |
|---|---|
| `instalar.sh` | instala, ajusta e confere |
| `testar-chave.py` | testa a chave da nuvem sem assinar nem pedir senha |
| `copias/` | os programas prontos que funcionaram: Âncora 0.1.0 e RemoteID 0.4.0 |
| `codigo-fonte/ancora-0.1.0/` | código do Âncora: [LLawli/flatpak-adv-br](https://github.com/LLawli/flatpak-adv-br), ramo `ancora`, commit `c9717cdd77ff16220c976491ee7b0397b81aa5a5` |
| `codigo-fonte/remoteid-0.4.0/` | código do RemoteID: [LLawli/RemoteID-linux](https://github.com/LLawli/RemoteID-linux), versão `v0.4.0`, commit `e3a0e4c15b626ad3ce490923c0b57d2060b64887` |
| `atalhos/` | ícones e início automático desligado |
| `limpeza/` | limpeza automática da autorização vencida (ver [Defeitos conhecidos](#defeitos-conhecidos)) |
| `ThawteTLSRSACAG1.pem` | certificado intermediário público da DigiCert que o site da Softplan não envia. Vale até 02/11/2027 |

O Âncora e o RemoteID usam a licença **GPL-3.0**. O texto está no arquivo `LICENSE` de cada pasta de `codigo-fonte/`. O Web Signer é da Softplan e vem do site oficial dela.

## Desinstalar
Não apaga o certificado da nuvem. Se quiser, antes use **Sair da conta** no menu do RemoteID e desligue as chaves dos navegadores no Âncora. Feche os navegadores e rode um comando de cada vez:
```bash
flatpak kill dev.lukakuuhaku.Ancora
```
```bash
flatpak uninstall --user dev.lukakuuhaku.Ancora.Driver.RemoteID dev.lukakuuhaku.Ancora
```
```bash
flatpak override --user --reset dev.lukakuuhaku.Ancora
```
```bash
flatpak mask --user --remove dev.lukakuuhaku.Ancora//
```
```bash
flatpak mask --user --remove dev.lukakuuhaku.Ancora.Driver.RemoteID//
```
```bash
systemctl --user disable --now ancora-limpar-sessao.timer
```
Se o instalador mostrou **"Base GNOME: congelada"**:
```bash
flatpak mask --user --remove org.gnome.Platform//51
```
```bash
sudo apt-get remove softplan-websigner
```
Depois, remova as extensões dos navegadores e, se quiser, apague `dev.lukakuuhaku.Ancora.desktop` e `ancora-encerrar.desktop` em `~/.local/share/applications/`, `dev.lukakuuhaku.Ancora.desktop` em `~/.config/autostart/`, `ancora-limpar-sessao` em `~/.local/bin/`, `ancora-limpar-sessao.service` e `ancora-limpar-sessao.timer` em `~/.config/systemd/user/` e a pasta `~/.local/share/ancora-p11kit-sistema`.
