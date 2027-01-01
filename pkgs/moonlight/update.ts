// bun pkgs/moonlight/update.ts <moonlight-source> [extensions-dist-ref]
import { $ } from 'bun';

type Manifest = {
  id: string;
  apiLevel?: number;
  meta?: { name?: string; tagline?: string; description?: string };
  settings?: Record<string, unknown>;
  dependencies?: string[];
};

type Plugin = {
  name: string;
  description: string;
  apiLevel: number | null;
  settings: Record<string, unknown>;
  dependencies: string[];
  hash?: string;
};

const EXTENSION_ID = /^[A-Za-z0-9_-]{1,64}$/;

// Read the same manifest as the official repo.json publisher, but from the
// pinned archive so the metadata and the hashed bytes cannot drift apart
function readManifest(asar: Buffer): Manifest {
  if (asar.length < 16 || asar.readUInt32LE(0) !== 4) {
    throw new Error('Invalid ASAR header');
  }
  // ASAR stores a length-prefixed JSON header followed by the packed files
  const headerSize = asar.readUInt32LE(4);
  const headerLen = asar.readUInt32LE(12);
  if (16 + headerLen > asar.length) {
    throw new Error('Truncated ASAR header');
  }
  const header = JSON.parse(asar.toString('utf8', 16, 16 + headerLen));
  const entry = header?.files?.['manifest.json'];
  if (!entry || entry.unpacked || typeof entry.size !== 'number' || entry.offset === undefined) {
    throw new Error('Missing packed manifest.json in ASAR');
  }
  const start = 8 + headerSize + Number(entry.offset);
  if (!Number.isSafeInteger(start) || start < 16 + headerLen || start + entry.size > asar.length) {
    throw new Error('ASAR manifest.json entry out of bounds');
  }
  return JSON.parse(asar.toString('utf8', start, start + entry.size));
}

const catalog = Bun.file(`${import.meta.dir}/catalog.json`);
const [source, ref = 'HEAD'] = Bun.argv.slice(2);
if (!source) throw new Error('Expected the packaged Moonlight source directory');
// The runtime copies core manifests verbatim from its pinned source tree
const { version } = await Bun.file(`${source}/package.json`).json();
const constants = await Bun.file(`${source}/packages/types/src/constants.ts`).text();
const level = constants.match(/^export const apiLevel = (\d+);/m);
if (!level) throw new Error('Missing Moonlight API level');
const apiLevel = Number(level[1]);

const plugins = new Map<string, Plugin>();
function add({ id, meta, settings, dependencies, apiLevel }: Manifest, hash?: string) {
  if (!EXTENSION_ID.test(id)) throw new Error(`Invalid Moonlight extension ID: ${id}`);
  if (plugins.has(id)) throw new Error(`Duplicate Moonlight extension: ${id}`);
  if (settings && Object.hasOwn(settings, 'enable'))
    throw new Error(`Reserved Moonlight setting: ${id}.enable`);
  plugins.set(id, {
    name: meta?.name ?? id,
    description: meta?.tagline ?? meta?.description ?? '',
    apiLevel: apiLevel ?? null,
    settings: settings ?? {},
    dependencies: dependencies ?? [],
    hash,
  });
}

const core = `${source}/packages/core-extensions/src`;
for await (const path of new Bun.Glob('*/manifest.json').scan(core)) {
  add(await Bun.file(`${core}/${path}`).json());
}
if (!plugins.size) throw new Error('Missing Moonlight core extensions');

const repo = 'repos/moonlight-mod/extensions-dist';
const revision = (await $`gh api ${repo}/commits/${ref} --jq .sha`.text()).trim();
const registry = await $`gh api ${repo}/tarball/${revision}`.arrayBuffer();
const extensions = await new Bun.Archive(registry).files(['*/exts/*.asar']);
if (!extensions.size) throw new Error('Empty Moonlight extension archive');
for (const [path, file] of extensions) {
  const bytes = Buffer.from(await file.arrayBuffer());
  const manifest = readManifest(bytes);
  if (!path.endsWith(`/exts/${manifest.id}.asar`)) throw new Error(`Unexpected ID in ${path}`);
  add(manifest, `sha256-${Bun.CryptoHasher.hash('sha256', bytes, 'base64')}`);
}

for (const [id, { dependencies }] of plugins) {
  for (const dep of dependencies) {
    if (!plugins.has(dep)) throw new Error(`Missing dependency ${dep} of ${id}`);
  }
}

const sorted = Object.fromEntries([...plugins.keys()].sort().map((id) => [id, plugins.get(id)]));
const result = { version, revision, apiLevel, plugins: sorted };
await Bun.write(catalog, `${JSON.stringify(result, null, 2)}\n`);
