# Documentação técnica — Chakra Sadhana para Android

## 1. Visão geral

Este projeto empacota o aplicativo web Chakra Sadhana em um aplicativo Android usando Capacitor. O HTML de origem está em `www/chakra.html`; antes da sincronização, `scripts/prepare-web-entry.mjs` copia o único HTML de origem em `www/` para `www/index.html`, ponto de entrada exigido pelo Capacitor. O nome original é preservado para nomear o APK. Não há etapa separada de compilação de frontend.

O fluxo recomendado neste repositório é o GitHub Actions. A compilação acontece em um runner Ubuntu, que instala Node.js e Java. Node.js, npm e Java não precisam estar no `PATH` do Windows para esse fluxo.

## 2. Estrutura do repositório

```text
.
├── www/
│   ├── chakra.html                # HTML de origem do aplicativo
│   ├── chakra.png                 # Ícone personalizado
│   └── index.html                 # Entrada gerada para o Capacitor (ignorada pelo Git)
├── scripts/
│   └── prepare-web-entry.mjs      # Prepara www/index.html para o Capacitor
├── android/
│   ├── app/
│   │   ├── build.gradle           # Configuração do app Android
│   │   └── src/main/              # Manifesto, Activity e recursos Android
│   ├── gradle/wrapper/            # Versão fixada do Gradle Wrapper
│   └── gradlew.bat                # Wrapper para builds locais no Windows
├── .github/workflows/
│   └── build-apk.yml              # Build e publicação do APK como artifact
├── capacitor.config.ts            # Identidade do app e pasta web
├── package.json                   # Dependências e comandos npm
├── package-lock.json              # Versões exatas das dependências npm
└── iniciar.bat                     # Abre ou dispara o workflow do GitHub
```

Arquivos gerados, como `www/index.html`, `node_modules/`, `android/.gradle/` e o APK em `android/app/build/`, são ignorados pelo Git.

## 3. Tecnologias e configurações

| Componente | Configuração atual |
| --- | --- |
| Capacitor Core, Android e CLI | `9.0.0` |
| TypeScript | `^7.0.2` |
| Node.js no GitHub Actions | `24` |
| Java no GitHub Actions | Temurin `21` |
| Android Gradle Plugin | `9.4.1` |
| Gradle Wrapper | `9.8.2` |
| `applicationId` / `appId` | `com.chakrasadhana.app` |
| Nome exibido | `Chakra Sadhana` |
| `minSdkVersion` | `26` |
| `compileSdkVersion` / `targetSdkVersion` | `37` |

As versões do Android SDK e das bibliotecas Android ficam em `android/variables.gradle`. O wrapper fixa a versão do Gradle em `android/gradle/wrapper/gradle-wrapper.properties`.

## 4. Fluxo principal: GitHub Actions

O workflow está em `.github/workflows/build-apk.yml` e:

1. É executado em todo `push` ou por solicitação manual (`workflow_dispatch`).
2. Usa `ubuntu-latest`.
3. Configura Node.js 24 e Java Temurin 21.
4. Instala as dependências com `npm ci`.
5. Prepara `www/index.html` a partir do HTML de origem e sincroniza o Capacitor com `npm run cap:sync`.
6. Compila o tipo Release e renomeia o APK com `./gradlew --no-daemon :app:renameReleaseApk`.
7. Publica o APK como artifact chamado `chakra-sadhana-apk`.

Para iniciar manualmente:

1. Abra **Actions** no repositório GitHub.
2. Selecione **Build Android APK** e clique em **Run workflow**.
3. Aguarde a execução terminar e baixe `chakra-sadhana-apk` na página da execução.

O `iniciar.bat` automatiza a abertura dessa página. Se o GitHub CLI (`gh`) estiver instalado e autenticado, tenta iniciar o workflow diretamente; caso contrário, abre a página para iniciar pelo botão **Run workflow**. O build do GitHub usa o código que já está no repositório remoto: alterações locais precisam ser enviadas ao GitHub antes de aparecerem no APK.

### Localização do APK

O APK fica dentro do artifact baixado. O nome usa o nome-base do HTML de origem em `www/`; neste projeto, `chakra.html` gera `chakra.apk`. Se o arquivo HTML for renomeado, o nome do APK acompanha essa alteração:

```text
android/app/build/outputs/apk/release/chakra.apk
```

## 5. Build local opcional

O build local não é o fluxo usado pelo `iniciar.bat`. Para compilar diretamente no Windows, instale e configure:

- Node.js 24 com npm;
- JDK 21;
- Android SDK com a plataforma Android 37;
- variáveis Android SDK necessárias ao Gradle, conforme a instalação local.

Na raiz do projeto, execute:

```powershell
npm ci
npm run cap:sync
cd android
.\gradlew.bat --no-daemon :app:renameReleaseApk
```

O comando `cap:sync` copia o único HTML de origem que não se chama `index.html` para `www/index.html`, exigido pelo Capacitor. O arquivo original é preservado. O APK local será gerado em `android/app/build/outputs/apk/release/chakra.apk`. O primeiro build do Gradle pode baixar componentes necessários e, portanto, requer conexão com a internet.

### Ícone do aplicativo

O build aceita imagens `.png`, `.jpg`, `.jpeg` ou `.webp` em `www/`. Se existir um arquivo chamado `icon.*` ou `icone.*`, ele será usado como ícone. Caso contrário, um único arquivo de imagem na pasta é detectado automaticamente; neste projeto, esse arquivo é `chakra.png`. Se houver várias imagens sem um nome `icon`/`icone`, o build para com uma mensagem para evitar escolher o ícone errado. Sem imagens compatíveis, mantém os ícones Android existentes.

## 6. Atualizar o conteúdo do aplicativo

1. Edite o HTML de origem em `www/` (atualmente `www/chakra.html`).
2. Para um build local, execute novamente `npm run cap:sync` antes do Gradle.
3. Para um build no GitHub, envie as alterações ao repositório. O workflow executa a sincronização automaticamente.

`capacitor.config.ts` define `webDir: 'www'`, o identificador `appId` e o nome `appName`. Se o identificador do aplicativo mudar, mantenha-o consistente com `applicationId` em `android/app/build.gradle` e com os recursos Android relacionados.

Não edite manualmente arquivos Android gerados pela sincronização do Capacitor sem verificar se a alteração precisa persistir após `cap sync`.

## 7. Assinatura e distribuição

O build `release` em `android/app/build.gradle` usa `signingConfigs.debug` quando não há credenciais de assinatura. O workflow mantém essa chave de debug em cache no GitHub Actions, permitindo atualizações entre builds consecutivos. Essa configuração é adequada apenas para testes e não para publicar na Google Play.

Para atualizações consistentes, configure uma chave de assinatura única nos GitHub Secrets:

- `ANDROID_KEYSTORE_BASE64`: conteúdo Base64 do arquivo `.jks`/`.keystore`;
- `ANDROID_KEYSTORE_PASSWORD`: senha do keystore;
- `ANDROID_KEYSTORE_ALIAS`: alias da chave;
- `ANDROID_KEYSTORE_KEY_PASSWORD`: senha da chave.

O workflow usa `github.run_number` como `versionCode` e `1.0.<run_number>` como `versionName`, fazendo com que cada execução receba uma versão Android superior à anterior. A atualização por cima exige o mesmo `applicationId` e o mesmo certificado de assinatura. Chaves diferentes ou um `versionCode` não superior fazem o Android solicitar desinstalação ou rejeitar a atualização.

## 8. Diagnóstico rápido

- **O `.bat` não encontra Node.js:** isso não impede o build pelo GitHub Actions; Node e Java são instalados no runner. O script abre a página do workflow quando o GitHub CLI não está disponível ou autenticado.
- **Alterações não aparecem no APK:** confirme que foram enviadas ao GitHub antes de iniciar o workflow e verifique a branch da execução.
- **O Capacitor informa que falta `www/index.html`:** use `npm run cap:sync`, que prepara o arquivo de entrada a partir do HTML de origem antes de sincronizar.
- **Há mais de um HTML de origem em `www/`:** mantenha um único arquivo HTML principal além de `index.html`; o script interrompe a sincronização para evitar escolher o arquivo errado.
- **Há várias imagens em `www/`:** nomeie a imagem desejada `icon.png`/`icone.png` (ou use outra extensão compatível). O build não escolhe arbitrariamente entre várias imagens.
- **O workflow falha:** abra a execução em **Actions** e consulte os logs da etapa com erro. Confirme especialmente dependências, configuração do Gradle e disponibilidade do SDK Android exigido.
- **O APK não é encontrado no artifact:** verifique se a etapa `:app:renameReleaseApk` terminou com sucesso e se o caminho de saída corresponde ao configurado no workflow.

## 9. Arquivos de referência

- `package.json` e `package-lock.json`: dependências e instalação npm.
- `capacitor.config.ts`: configuração do Capacitor.
- `android/app/build.gradle`: identificador Android, versão e assinatura do build.
- `android/variables.gradle`: níveis de SDK e versões das bibliotecas Android.
- `.github/workflows/build-apk.yml`: automação de build e publicação do artifact.
- `iniciar.bat`: atalho Windows para iniciar ou abrir o workflow do GitHub Actions.
