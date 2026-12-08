import { readFile, writeFile } from 'node:fs/promises';
import { pathToFileURL } from 'node:url';

const [patcher, file, abi] = process.argv.slice(2);
// The patcher's store path is only known when the build runs it
const { patchPhoenixHost } = await import(pathToFileURL(`${patcher}/src/native/host.ts`).href);
const bytes = new Uint8Array(await readFile(file));
patchPhoenixHost(bytes, abi);
await writeFile(file, bytes);
