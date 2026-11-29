import { mkdir } from "node:fs/promises";
import { createWriteStream, readFileSync, writeFileSync } from 'node:fs';
import { pipeline } from 'node:stream/promises';
import { join } from 'node:path';
import { createRequire } from 'node:module';
import yazl from 'yazl';

const { version } = createRequire(import.meta.url)('../package.json');

const dir = 'windows-build';
const zip = new yazl.ZipFile();
for (const name of ['Starlight-Hollow-Portable.exe', 'Starlight-Hollow-Setup.exe']) {
  zip.addFile(join(dir, name), name, { compress: false });
}
// The readme is a template; its first line carries the version, which used to
// stay frozen at whatever the file was written with (beta.11 shipped reading
// "0.1.5-beta.1"). Stamp the version the package was actually built from.
const readme = readFileSync('desktop/START-HERE.txt', 'utf8')
  .replace(/^Starlight Hollow \S+/, `Starlight Hollow ${version}`);
writeFileSync('desktop/START-HERE.generated.txt', readme);
zip.addFile('desktop/START-HERE.generated.txt', 'START-HERE.txt');
zip.end();
await mkdir("artifacts", { recursive: true });
await pipeline(zip.outputStream, createWriteStream('artifacts/Starlight-Hollow-Windows-x64.zip'));
