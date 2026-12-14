import { copyFileSync, readdirSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const projectRoot = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const webDirectory = join(projectRoot, 'www');
const indexFile = join(webDirectory, 'index.html');
const htmlFiles = readdirSync(webDirectory, { withFileTypes: true })
  .filter((entry) => entry.isFile() && entry.name.toLowerCase().endsWith('.html'))
  .map((entry) => entry.name);
const sourceFiles = htmlFiles.filter((file) => file !== 'index.html');

if (sourceFiles.length > 1) {
  throw new Error(
    `More than one source HTML file was found in www: ${sourceFiles.join(', ')}. Keep one source HTML file before syncing.`,
  );
}

const sourceFile = sourceFiles.length === 1
  ? join(webDirectory, sourceFiles[0])
  : htmlFiles.includes('index.html')
    ? indexFile
    : null;

if (!sourceFile) {
  throw new Error('No HTML entry file was found in www.');
}

if (sourceFile !== indexFile) {
  copyFileSync(sourceFile, indexFile);
  console.log(`Prepared Capacitor entry point from www/${sourceFiles[0]}.`);
} else {
  console.log('Using existing www/index.html as the Capacitor entry point.');
}
