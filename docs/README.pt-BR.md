<p align="right"><a href="../README.md" title="English">EN</a> · <a href="README.es.md" title="Español">ES</a> · <a href="README.de.md" title="Deutsch">DE</a> · <a href="README.pl.md" title="Polski">PL</a> · PT-BR · <a href="README.zh-Hans.md" title="简体中文">简体</a> · <a href="README.zh-Hant.md" title="繁體中文">繁體</a> · <a href="README.ja.md" title="日本語">日本語</a> · <a href="README.ru.md" title="Русский">РУС</a></p>

<h1 align="center">
  <img src="../Assets/readme-header.svg" alt="Disbar" width="188" height="64">
</h1>

<p align="center">
  Oculte a incômoda Atividade ao Vivo e o ícone da barra de menus do recurso <strong>Ignorar Proteção do Sistema e dos Apps</strong>. Você não precisa da Apple de babá!
</p>

<p align="center">
  <strong><a href="https://github.com/stuible/disbar/releases/latest">Baixar o Disbar</a></strong>
  &nbsp;·&nbsp; <a href="#instalar-com-o-homebrew">Instalar com o Homebrew</a>
  &nbsp;·&nbsp; macOS 27.3 e 27.4
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../Assets/screenshots/main-dark.pt-BR.png">
    <img src="../Assets/screenshots/main-light.pt-BR.png" alt="A janela do Disbar: o Disbar está ativado e o Indicador de Ignorar Proteção está em Nenhum, então nem a Atividade ao Vivo nem o ícone da barra de menus aparecem." width="500">
  </picture>
</p>

## Recursos

- **Escolha o que o macOS mostra** quando um app usa o recurso Ignorar Proteção: nada, um pequeno ícone na barra de menus ou a Atividade ao Vivo (a pílula da Dynamic Island nos modelos compatíveis de MacBook Pro).
- **Apps de Confiança:** mostre esse indicador só para os apps em que você não confia, para que os apps que você usa sempre não incomodem. Também dá para confiar em novos apps automaticamente.
- **Mantém tudo assim:** remove o ícone da barra de menus quando o macOS o traz de volta depois de reiniciar, sair do repouso ou desbloquear o Mac, geralmente antes que você o veja. Também funciona sem a permissão Ignorar Proteção ([#25](https://github.com/stuible/disbar/issues/25)).

## Download e instalação

**[Baixe a versão mais recente (`Disbar.dmg`)](https://github.com/stuible/disbar/releases/latest)** (macOS 27.3 ou posterior, Apple Silicon).

1. **Instale:** abra o DMG e arraste o **Disbar** para **Aplicativos**.
2. **Abra o Disbar** e clique em **Continuar** na tela de boas-vindas.
3. **Permita o acesso:** clique em **Permitir…** ao lado de cada arquivo de ajustes e depois em **Permitir** na janela que abrir. Se o macOS perguntar sobre dados de outros apps, clique em **Permitir**. Não é preciso ativar o Acesso Total ao Disco.
   - **Ignorar Proteção do Sistema e dos Apps (recomendado):** permite que o Disbar confirme que o ícone da barra de menus sumiu e o remova de novo imediatamente se ele voltar. Sem essa permissão, o Disbar ainda oculta o ícone usando o registro do macOS, mas não consegue confirmar isso na tela. Clique em **Abrir Ajustes…**, adicione o Disbar com **+**, clique em **Ignorar Proteções do Sistema**, depois em **OK** ao lado de cada item e em **Permitir Anulação da Proteção do Sistema e dos Apps**.
4. Clique em **Continuar** e **escolha o que você vê:** **Nenhum**, **Ícone da Barra de Menus** ou **Atividade ao Vivo**. Se escolher o ícone ou a Atividade ao Vivo, use **Mostrar para** para selecionar **Todos os Apps** ou só os **Apps Não Confiáveis**. Depois, clique em **Concluir**.

O Disbar muda apenas dois arquivos de ajustes do próprio macOS: a lista da barra de menus da Central de Controle (`~/Library/Group Containers/group.com.apple.controlcenter/Library/Preferences`) e a lista de apps com a Atividade ao Vivo oculta (`~/Library/Preferences/com.apple.universalaccess.plist`). Nada sai do seu Mac.

### Como usar o Disbar

- **Indicador de Ignorar Proteção:** o que o macOS mostra enquanto um app usa o recurso Ignorar Proteção.
  - **Nenhum:** nada. O Disbar oculta tanto a Atividade ao Vivo quanto o ícone da barra de menus que o macOS mostra no lugar dela.
  - **Ícone da Barra de Menus:** as Atividades ao Vivo ficam ocultas, e só o pequeno ícone da barra de menus aparece.
  - **Atividade ao Vivo:** a Atividade ao Vivo, como o macOS a mostra.
- **Mostrar para:** **Todos os Apps** ou só os **Apps Não Confiáveis**. Com **Apps Não Confiáveis**, a lista **Apps de Confiança** mostra todos os apps que usam o recurso Ignorar Proteção, começando pelos usados mais recentemente. Ative um app para confiar nele: apps de confiança nunca mostram um indicador. **Confiar em novos apps automaticamente** define se os apps que o Disbar ainda não viu também são de confiança. **+** adiciona um app e confia nele. Com **Atividade ao Vivo**, **−** remove um app da lista.

### Solução de problemas

- **Confira a mensagem de status** no topo da janela do Disbar. Ela diz o que o Disbar confirmou ou o que precisa da sua atenção. Se houver algo que você possa fazer dali, um botão aparece abaixo da mensagem.
- **O acesso está faltando ou foi removido:** escolha **Disbar › Permissões…** para reabrir a etapa de acesso e clique em **Permitir…** novamente.
- **O ícone voltou depois de reiniciar, ou o status diz que o Disbar “não consegue confirmar”:** verifique se a permissão Ignorar Proteção do Sistema e dos Apps está ativada para o Disbar. Mesmo com ela, às vezes o macOS não consegue informar se o ícone está visível. Nesse caso, o Disbar mostra um ponto de interrogação e tenta ocultar o ícone de novo se o registro indicar que ele apareceu há pouco. Sem essa permissão, o Disbar usa o registro do macOS para remover o ícone depois do início de sessão, da saída do repouso e das reinicializações do MenuBarAgent, mas não consegue verificar a tela.

### Desinstalação

Abra o Disbar e escolha **Disbar › Desinstalar o Disbar…**. O Disbar restaura os ajustes da barra de menus e das Atividades ao Vivo que salvou antes de mudá-los, sai dos Itens de Início e se move para o Lixo. Depois, você pode remover o acesso dele em **Ajustes do Sistema › Privacidade e Segurança**.

## Por quê?

No macOS 27.3 e posterior, apps com a permissão **Ignorar Proteção do Sistema e dos Apps** (chamada de _Acessibilidade_ em versões anteriores do macOS) fazem aparecer uma Atividade ao Vivo permanente, ou uma pílula na Dynamic Island nos modelos compatíveis de MacBook Pro. Essa verruga na interface é feia para alguns e ofensiva para outros. Mesmo que você desative a Atividade ao Vivo de cada app nos Ajustes do Sistema, o macOS a substitui por um ícone permanente na barra de menus, que pertence ao `AXVisualSupportAgent` e não pode ser ocultado pelos ajustes normais do macOS.

> [!NOTE]
> Ei, Apple! Por favor, faça um [Sherlock](https://en.wikipedia.org/wiki/Sherlock_(software)#Sherlocked_as_a_term) com este app! (Ou seja: inclua a função dele no macOS e torne-o desnecessário.)

### Como o Disbar funciona

O Disbar muda dois ajustes do macOS para você: um oculta a Atividade ao Vivo, e o outro remove da barra de menus o ícone que aparece no lugar dela. São ajustes que você mesmo poderia mudar se o macOS tivesse botões para eles. O Disbar funciona discretamente em segundo plano e muda os dois de novo se o macOS reativar o indicador, por exemplo depois de reiniciar ou quando outro app começa a usar o recurso Ignorar Proteção.

**Por que é seguro**

- A Proteção da Integridade do Sistema (SIP) continua ativada. O Disbar não altera arquivos do sistema nem instala nada fora do próprio app.
- O Disbar só mexe nos ajustes desses dois indicadores. O Foco, o Relógio, a Central de Notificações e as Atividades ao Vivo de outros apps continuam funcionando normalmente.
- O Disbar salva os ajustes originais primeiro. **Disbar › Desinstalar o Disbar…** os restaura.
- Os Ajustes do Sistema continuam mostrando quais apps têm a permissão Ignorar Proteção, então você sempre pode conferir ali.

**Do que ele precisa**

- macOS 27.3 ou posterior em um Mac com Apple Silicon.
- Acesso a dois arquivos de ajustes. Você escolhe cada um durante a configuração, e o macOS dá ao Disbar acesso só a eles. Não é preciso ativar o Acesso Total ao Disco.
- Opcional: a permissão Ignorar Proteção do Sistema e dos Apps para o próprio Disbar, para que ele possa ver a barra de menus e confirmar que o ícone sumiu.

<details>
<summary><strong>Os detalhes para nerds</strong></summary>

- **Ocultar a Atividade ao Vivo:** chama `_AXAPIUsageSetLiveActivityHiddenForClient` em `/usr/lib/libAccessibility.dylib` para cada app que o macOS lista como cliente do recurso Ignorar Proteção: todos os apps ou só os de confiança. Com **Atividade ao Vivo** para **Todos os Apps**, o Disbar apenas desfaz as próprias mudanças. Enquanto algo estiver oculto, o Disbar observa a lista do macOS de apps que usam o recurso Ignorar Proteção, novos “event taps” e o registro unificado público (eventos de Atividade ao Vivo do `MenuBarAgent`) para perceber novos apps em um ou dois segundos, com uma verificação a cada 15 segundos como reserva.
- **Ícone da barra de menus para apps não confiáveis:** as Atividades ao Vivo ficam ocultas para todos os apps, e o Disbar só volta a mostrar o ícone da barra de menus enquanto um app fora da lista Apps de Confiança estiver usando o recurso Ignorar Proteção.
- **Ocultar o ícone da barra de menus:** usa `CFPreferences` para desativar o item de status do `AXVisualSupportAgent`, tanto nas preferências gerais do usuário quanto nas específicas do Mac. Na lista `trackedApplications` da Central de Controle, o Disbar muda apenas `isAllowed` em uma entrada existente e preserva os outros ajustes dela. O `MenuBarAgent` ignora esse ajuste quando cria um novo ícone, como faz ao sair do repouso, desbloquear ou iniciar a sessão. Ele só obedece a uma mudança de permitido para não permitido feita depois disso, que interpreta como se o usuário tivesse removido o ícone, então não é preciso arrastar com ⌘. Por isso, enquanto não há ícone, o Disbar deixa a entrada como permitida e a marca como não permitida assim que o registro unificado mostra o `MenuBarAgent` criando um, geralmente antes que ele seja desenhado. Se já houver um ícone aparecendo, o Disbar o marca rapidamente como permitido e depois como não permitido de novo. Ao encerrar o Disbar, a entrada fica como não permitida. Com a permissão Ignorar Proteção, o Disbar verifica a barra de menus diretamente (Acessibilidade). Sem ela, o Disbar observa no registro unificado os eventos de cena dos itens de status do `MenuBarAgent` e considera como confirmação o cancelamento do registro das cenas do ícone após a mudança. É um forte indício, mas não o mesmo que olhar a tela, e por isso a janela diz que “não consegue confirmar”.
- **Acesso a apenas dois arquivos de ajustes:** os dois são protegidos pelo macOS. Escolher cada um em um painel de abertura dentro do Disbar dá a ele acesso só àquele arquivo ou pasta, e a pasta da Central de Controle também recebe a permissão do macOS para dados de outros apps. O macOS se lembra dos dois, e o Disbar também guarda um marcador com escopo de segurança (“security-scoped bookmark”) para cada um. As preferências do AXVisualSupportAgent específicas do Mac não precisam de permissão.
- **Todo o resto continua funcionando:** o Foco, as Atividades ao Vivo de outros apps e o acesso à Central de Notificações pelo relógio funcionam normalmente.
- **A SIP continua ativada:** o Disbar nunca modifica arquivos do sistema nem exige desativar a Proteção da Integridade do Sistema.

</details>

## Instalar com o Homebrew

```bash
brew trust stuible/tap   # versões mais novas do Homebrew pedem para confiar uma vez em taps de terceiros
brew install --cask stuible/tap/disbar
```

Depois, abra o Disbar em Aplicativos e siga a configuração acima. O Disbar se atualiza sozinho, então `brew upgrade` não é necessário. Use `brew uninstall --cask disbar` para removê-lo.

## Abrir o Disbar sem a janela

**Abrir no início da sessão** já inicia o Disbar em segundo plano. Se você inicia o Disbar de outra forma, como por um script ou outro lançador, use sempre este comando:

```bash
open -gn -a Disbar --args --background
```

Se o Disbar já estiver aberto, o comando não mexe na janela dele. Para ver a janela, abra o Disbar normalmente.

Se você usava o comando anterior, adicione `-gn` ao seu script. O `-g` mantém o Disbar em segundo plano, e o `-n` garante que o macOS passe `--background` para um novo processo. Esse processo é encerrado se o Disbar já estiver aberto. Sem o `-n`, o macOS pode descartar o argumento e abrir a janela.

## Ajude a traduzir o Disbar

Adicione seu idioma, ou melhore um que o Disbar já tenha, com um pull request. Todo o texto fica em um só arquivo, e você não precisa do Xcode. **[Como traduzir o Disbar (em inglês)](../Localization/README.md)**

## Compilar a partir do código-fonte (desenvolvedores)

### Requisitos

- **macOS 27.3 ou posterior** (Apple Silicon)
- **Xcode 27.3 ou posterior**, selecionado com `xcode-select`. Só as Command Line Tools não conseguem compilar o código SwiftUI do Disbar nem as traduções.
  - O `build.sh` baixa o [Sparkle](https://sparkle-project.org) (usado nas atualizações automáticas) em `Vendor/` na primeira vez que é executado.
  - O `build.sh` compila o pacote do Icon Composer para o macOS 27 (`Assets/AppIcon.icon`) e as traduções (`Localization/Localizable.xcstrings`) e os inclui no app.

### Compilar e executar localmente

```bash
git clone https://github.com/stuible/disbar.git
cd disbar
chmod +x build.sh
./build.sh
```

Copie o app compilado para `/Applications` e abra-o:

```bash
rm -rf /Applications/Disbar.app
ditto build/Disbar.app /Applications/Disbar.app
open /Applications/Disbar.app
```

### Assinatura de código e permissões persistentes

O `build.sh` procura automaticamente uma identidade de assinatura nas suas chaves, nesta ordem (você também pode definir uma com `SIGN_IDENTITY="Your Cert" ./build.sh`):

1. `Developer ID Application:` assina com `--options runtime --timestamp` (pronto para notarização).
2. `Apple Development:` mantém a permissão **Ignorar Proteção do Sistema e dos Apps** entre compilações locais.
3. Ad hoc (`-`): alternativa quando não há certificado instalado (o macOS vai exigir que você conceda a permissão de novo depois de cada compilação).

O macOS vincula o acesso a arquivos e a permissão Ignorar Proteção do Disbar à identidade de assinatura e ao identificador do pacote. Para testar a configuração do zero sem mexer nas permissões de uma cópia instalada, copie o app compilado para um caminho que contenha `/build/` (em qualquer outro lugar, o Disbar oferece se mover para Aplicativos), dê a ele outro `CFBundleIdentifier` e assine-o de novo como ad hoc. Cópias ad hoc ocultam e mostram o ícone da barra de menus mais devagar do que uma versão assinada em /Applications, então avalie a velocidade com uma versão assinada.

### Notarizar uma versão manualmente

Se você tem um certificado `Developer ID Application` e um perfil do `notarytool` configurado nas chaves:

```bash
./build.sh
ditto -c -k --sequesterRsrc --keepParent build/Disbar.app /tmp/Disbar-notary.zip
xcrun notarytool submit /tmp/Disbar-notary.zip --keychain-profile "YOUR_PROFILE" --wait
xcrun stapler staple build/Disbar.app
spctl --assess --type execute --verbose=4 build/Disbar.app
```

## Créditos

- **Ocultar o ícone da barra de menus:** o ajuste `NSStatusItem VisibleCC Item-0` foi descoberto por [u/JBMLHHT](https://www.reddit.com/user/JBMLHHT/) [nesta conversa do r/MacOSBeta](https://www.reddit.com/r/MacOSBeta/comments/1yalagn/), com um comando atualizado [compartilhado por @itspdfu](https://x.com/itspdfu/status/2127992406125498643). O script para a lista `trackedApplications` da Central de Controle vem da conversa do [r/MacOSBeta](https://www.reddit.com/r/MacOSBeta/) sobre o macOS 27.3 RC.
- **Acesso sem o Acesso Total ao Disco:** o [NoLive (`syscl/NoLive`)](https://github.com/syscl/NoLive), de [@syscl](https://github.com/syscl), mostrou que é possível conceder acesso por arquivo. [@Ein-Tim](https://github.com/Ein-Tim) nos indicou o projeto, e [@adinklotz](https://github.com/adinklotz) pediu permissões mais restritas em [#11](https://github.com/stuible/disbar/issues/11).
- **Perceber novas Atividades ao Vivo:** a abordagem com o registro unificado é inspirada no [Dimble (`fif7y/dimble`)](https://github.com/fif7y/dimble).
- **Atualizações automáticas:** [Sparkle](https://sparkle-project.org).

## Licença

[MIT](../LICENSE)
