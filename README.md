# Chakra Sadhana para Android

## Português

Este projeto empacota o aplicativo web **Chakra Sadhana** como um aplicativo Android usando Capacitor.

O fluxo recomendado é o GitHub Actions: o repositório contém um workflow que instala as ferramentas necessárias, prepara o conteúdo web e gera um APK. Não é necessário instalar Node.js ou Java no computador para usar esse fluxo.

### Funcionalidades

- Aplicativo web convertido em APK Android.
- Build automatizado com GitHub Actions.
- APK disponibilizado como artifact do workflow.
- Build local opcional no Windows.
- Preparação automática do ponto de entrada do Capacitor.

### Tecnologias

- Capacitor 9
- Android
- Gradle
- Node.js e npm
- GitHub Actions

### Estrutura principal

```text
.
├── www/
│   ├── chakra.html        # Conteúdo principal do aplicativo
│   └── chakra.png         # Ícone detectado pelo build
├── scripts/
│   └── prepare-web-entry.mjs
├── android/
├── .github/workflows/
│   └── build-apk.yml
├── capacitor.config.ts
├── package.json
└── iniciar.bat
```

### Gerar o APK pelo GitHub

1. Envie suas alterações para o repositório GitHub.
2. Abra a aba **Actions**.
3. Selecione **Build Android APK**.
4. Clique em **Run workflow** e confirme.
5. Ao terminar, abra a execução e baixe o artifact **chakra-sadhana-apk**.

O arquivo `iniciar.bat`, no Windows, tenta iniciar o workflow pelo GitHub CLI ou abre a página de Actions para execução manual.

O APK gerado é normalmente chamado `chakra.apk` e fica dentro do artifact baixado.

### Atualizar o aplicativo

1. Edite `www/chakra.html`.
2. Envie o arquivo atualizado para o GitHub.
3. Execute o workflow novamente.

O workflow incrementa automaticamente `versionCode` e `versionName` em cada execução. Ao instalar o novo APK sobre o existente, o Android fará uma atualização quando o pacote tiver o mesmo `applicationId` e a mesma assinatura digital.

O script `scripts/prepare-web-entry.mjs` copia o único HTML principal de `www/` para `www/index.html`, que é o ponto de entrada esperado pelo Capacitor.

Mantenha apenas um arquivo HTML principal em `www/`, além de `index.html`. Se houver vários HTMLs, a preparação será interrompida para evitar selecionar o arquivo errado.

### Build local opcional

No Windows, instale Node.js 24, JDK 21 e Android SDK compatível com Android 37. Na raiz do projeto:

```powershell
npm ci
npm run cap:sync
cd android
.\gradlew.bat --no-daemon :app:renameReleaseApk
```

O APK local será criado em `android/app/build/outputs/apk/release/chakra.apk`.

### Ícone

O projeto aceita imagens `.png`, `.jpg`, `.jpeg` ou `.webp` em `www/`. Use `icon.*` ou `icone.*` para definir o ícone preferencial. Se houver apenas uma imagem na pasta, ela será detectada automaticamente. Se existirem várias imagens sem nome `icon`/`icone`, o build será interrompido para evitar a escolha incorreta.

### Assinatura e distribuição

Sem GitHub Secrets de assinatura, o build de release usa uma chave de debug armazenada no cache do GitHub Actions. Ela serve para testes e permite atualizações consecutivas pelos builds do workflow, mas não é adequada para publicação na Google Play. Para distribuição permanente, configure uma chave de release protegida como secrets:

- `ANDROID_KEYSTORE_BASE64`: arquivo `.jks`/`.keystore` codificado em Base64;
- `ANDROID_KEYSTORE_PASSWORD`;
- `ANDROID_KEYSTORE_ALIAS`;
- `ANDROID_KEYSTORE_KEY_PASSWORD`.

Não instale outra versão criada com uma chave diferente sobre o aplicativo já instalado. Nesse caso, o Android exige desinstalar a versão anterior.

### Solução de problemas

- **Alterações não aparecem no APK:** confirme que foram enviadas ao GitHub e que o workflow foi iniciado na branch correta.
- **`www/index.html` não existe:** execute `npm run cap:sync`.
- **Há vários arquivos HTML em `www/`:** mantenha somente o HTML principal, além do arquivo gerado `index.html`.
- **Há várias imagens e o build falha:** nomeie o ícone desejado como `icon.png` ou `icone.png`.
- **O workflow falha:** abra a execução em Actions e consulte os logs da etapa com erro.

Consulte [DOCUMENTACAO_TECNICA.md](DOCUMENTACAO_TECNICA.md) para detalhes técnicos.

---

## English

This project packages the **Chakra Sadhana** web application as an Android application using Capacitor.

The recommended workflow is GitHub Actions: the repository includes a workflow that installs the required tools, prepares the web content and generates an APK. Node.js and Java do not need to be installed on the local computer for this workflow.

### Features

- Web application packaged as an Android APK.
- Automated build with GitHub Actions.
- APK published as a workflow artifact.
- Optional local build on Windows.
- Automatic preparation of the Capacitor entry point.

### Technologies

- Capacitor 9
- Android
- Gradle
- Node.js and npm
- GitHub Actions

### Main structure

```text
.
├── www/
│   ├── chakra.html        # Main application content
│   └── chakra.png         # Icon detected by the build
├── scripts/
│   └── prepare-web-entry.mjs
├── android/
├── .github/workflows/
│   └── build-apk.yml
├── capacitor.config.ts
├── package.json
└── iniciar.bat
```

### Generate the APK with GitHub

1. Push your changes to the GitHub repository.
2. Open the **Actions** tab.
3. Select **Build Android APK**.
4. Click **Run workflow** and confirm.
5. When the run finishes, open it and download the **chakra-sadhana-apk** artifact.

On Windows, `iniciar.bat` tries to start the workflow with GitHub CLI or opens the Actions page for manual execution.

The generated APK is normally named `chakra.apk` and is located inside the downloaded artifact.

### Update the application

1. Edit `www/chakra.html`.
2. Push the updated file to GitHub.
3. Run the workflow again.

`scripts/prepare-web-entry.mjs` copies the only main HTML file from `www/` to `www/index.html`, which is the entry point expected by Capacitor.

Keep only one main HTML file in `www/`, in addition to `index.html`. If multiple HTML files are found, preparation stops to avoid selecting the wrong file.

### Optional local build

On Windows, install Node.js 24, JDK 21 and an Android SDK compatible with Android 37. From the project root:

```powershell
npm ci
npm run cap:sync
cd android
.\gradlew.bat --no-daemon :app:renameReleaseApk
```

The local APK will be created at `android/app/build/outputs/apk/release/chakra.apk`.

### Icon

The project accepts `.png`, `.jpg`, `.jpeg` or `.webp` images in `www/`. Use `icon.*` or `icone.*` to define the preferred icon. If there is only one image in the folder, it is detected automatically. If multiple images exist without an `icon`/`icone` name, the build stops to avoid selecting the wrong one.

### Signing and distribution

The current release build uses the debug signing configuration. It is suitable for testing and installation, but not for publishing to Google Play. Before public distribution, configure a protected release key and use GitHub Secrets or another secure credentials mechanism.

### Troubleshooting

- **Changes do not appear in the APK:** confirm that they were pushed to GitHub and that the workflow was started on the correct branch.
- **`www/index.html` does not exist:** run `npm run cap:sync`.
- **Multiple HTML files exist in `www/`:** keep only the main HTML file, in addition to the generated `index.html`.
- **Multiple images exist and the build fails:** name the desired icon `icon.png` or `icone.png`.
- **The workflow fails:** open the run in Actions and inspect the logs for the failing step.

See [DOCUMENTACAO_TECNICA.md](DOCUMENTACAO_TECNICA.md) for technical details.
