// Apply a patch with the browser patcher under Node, as the page does:
// node tools/apply_patch.mjs PATCH FILE [FILE]
// FILE is Waldorf's update or an OS 2.33 ROM image; give both halves of a
// split ROM image. Prints the SHA-256 of
// the patched OS and of the patched file (update_sha256 or rom_sha256) as JSON.
import {readFileSync} from 'node:fs';
import {patchFirmware, sha256} from '../web/patcher.mjs';

const [patch, ...inputs] = process.argv.slice(2);
const layout = new URL('../src/patch_layout.json', import.meta.url);
try {
  const result = await patchFirmware(inputs.map(name => ({name, data: new Uint8Array(readFileSync(name))})),
    {patch: JSON.parse(readFileSync(patch)), layout: JSON.parse(readFileSync(layout))});
  console.log(JSON.stringify({overlay_sha256: await sha256(result.overlay), [`${result.kind}_sha256`]: await sha256(result.output)}));
} catch (error) {
  console.error(error.message);
  process.exit(1);
}
