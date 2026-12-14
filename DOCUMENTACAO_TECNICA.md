# Documentação técnica — Chakra Sadhana para Android

## 1. Visão geral

Este projeto empacota o aplicativo web Chakra Sadhana em um aplicativo Android usando Capacitor. A interface e a lógica do app estão em `www/index.html`; não há etapa separada de compilação de frontend. O Capacitor copia esse conteúdo para o projeto Android, que é compilado pelo Gradle.

O fluxo recomendado neste repositório é o GitHub Actions. A compilação acontece em um runner Ubuntu, que instala Node.js e Java. Node.js, npm e Java não precisam estar no `PATH` do Windows para esse fluxo.

## 2. Estrutura do repositório

```text
.
├── www/
│   └── index.html                 # Interface e lógica web do aplicativo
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

Arquivos gerados, como `node_modules/`, `android/.gradle/` e o APK em `android/app/build/`, são ignorados pelo Git.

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
5. Sincroniza o projeto Android com `npx cap sync android`.
6. Compila o tipo Release e renomeia o APK com `./gradlew --no-daemon :app:renameReleaseApk`.
7. Publica o APK como artifact chamado `chakra-sadhana-apk`.

Para iniciar manualmente:

1. Abra **Actions** no repositório GitHub.
2. Selecione **Build Android APK** e clique em **Run workflow**.
3. Aguarde a execução terminar e baixe `chakra-sadhana-apk` na página da execução.

O `iniciar.bat` automatiza a abertura dessa página. Se o GitHub CLI (`gh`) estiver instalado e autenticado, tenta iniciar o workflow diretamente; caso contrário, abre a página para iniciar pelo botão **Run workflow**. O build do GitHub usa o código que já está no repositório remoto: alterações locais precisam ser enviadas ao GitHub antes de aparecerem no APK.

### Localização do APK

O APK fica dentro do artifact baixado. Como a entrada web é `www/index.html`, o arquivo gerado se chama `index.apk`:

```text
android/app/build/outputs/apk/release/index.apk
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
npx cap sync android
cd android
.\gradlew.bat --no-daemon :app:renameReleaseApk
```

O APK local será gerado em `android/app/build/outputs/apk/release/index.apk`, usando o nome-base do HTML de entrada. O primeiro build do Gradle pode baixar componentes necessários e, portanto, requer conexão com a internet.

### Ícone do aplicativo

O build procura na raiz de `www/` um arquivo chamado `icon` ou `icone` com extensão `.png`, `.jpg`, `.jpeg` ou `.webp` (por exemplo, `www/icon.png`). Se encontrar um, usa-o como ícone do APK. Se não encontrar, mantém os ícones Android já existentes em `android/app/src/main/res/`. A detecção é feita pelo Gradle tanto no build local quanto no GitHub Actions.

## 6. Atualizar o conteúdo do aplicativo

1. Edite `www/index.html`.
2. Para um build local, execute novamente `npx cap sync android` antes do Gradle.
3. Para um build no GitHub, envie as alterações ao repositório. O workflow executa a sincronização automaticamente.

`capacitor.config.ts` define `webDir: 'www'`, o identificador `appId` e o nome `appName`. Se o identificador do aplicativo mudar, mantenha-o consistente com `applicationId` em `android/app/build.gradle` e com os recursos Android relacionados.

Não edite manualmente arquivos Android gerados pela sincronização do Capacitor sem verificar se a alteração precisa persistir após `cap sync`.

## 7. Assinatura e distribuição

O build `release` em `android/app/build.gradle` usa `signingConfigs.debug`. Isso produz um APK instalável para testes, mas **não é uma configuração adequada para publicar na Google Play**. Para distribuição, configure uma chave de assinatura de release e proteja as credenciais (por exemplo, em GitHub Secrets); não versione arquivos de chave nem senhas.

## 8. Diagnóstico rápido

- **O `.bat` não encontra Node.js:** isso não impede o build pelo GitHub Actions; Node e Java são instalados no runner. O script abre a página do workflow quando o GitHub CLI não está disponível ou autenticado.
- **Alterações não aparecem no APK:** confirme que foram enviadas ao GitHub antes de iniciar o workflow e verifique a branch da execução.
- **A sincronização local está desatualizada:** execute `npx cap sync android` após alterar o conteúdo web.
- **O workflow falha:** abra a execução em **Actions** e consulte os logs da etapa com erro. Confirme especialmente dependências, configuração do Gradle e disponibilidade do SDK Android exigido.
- **O APK não é encontrado no artifact:** verifique se a etapa `:app:renameReleaseApk` terminou com sucesso e se o caminho de saída corresponde ao configurado no workflow.

## 9. Arquivos de referência

- `package.json` e `package-lock.json`: dependências e instalação npm.
- `capacitor.config.ts`: configuração do Capacitor.
- `android/app/build.gradle`: identificador Android, versão e assinatura do build.
- `android/variables.gradle`: níveis de SDK e versões das bibliotecas Android.
- `.github/workflows/build-apk.yml`: automação de build e publicação do artifact.
- `iniciar.bat`: atalho Windows para iniciar ou abrir o workflow do GitHub Actions.
