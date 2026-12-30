// patchFirmware is embedded alongside this UI when packaged.

const input = document.querySelector('#firmware');
const status = document.querySelector('#status');
const downloads = document.querySelector('#downloads');
const UPDATE_NAME = downloads.dataset.updateName;
const MAX_PICK_BYTES = 1000000;
let outputUrls = [];

function offer(name, data, type) {
  const url = URL.createObjectURL(new Blob([data], {type}));
  outputUrls.push(url);
  const link = document.createElement('a');
  link.href = url;
  link.download = name;
  link.textContent = `Download ${name}`;
  downloads.append(link);
  return link;
}

input.addEventListener('change', async () => {
  const picked = [...input.files];
  if (!picked.length) return;
  input.disabled = true;
  downloads.replaceChildren();
  outputUrls.forEach(url => URL.revokeObjectURL(url));
  outputUrls = [];
  status.textContent = picked.length > 1 ? 'Checking files…' : 'Checking file…';
  status.dataset.error = 'false';
  try {
    if (!globalThis.crypto?.subtle) throw new Error('Use a current browser, or open the hosted patcher over HTTPS.');
    if (picked.some(file => file.size > MAX_PICK_BYTES)) throw new Error('Choose Waldorf’s OS 2.33 update (mw2_xt_xtk_sys_v233.mid) or an OS 2.33 ROM image.');
    const bundle = JSON.parse(document.querySelector('#firmware-data').textContent);
    const sources = await Promise.all(picked.map(async file =>
      ({name: file.name, data: new Uint8Array(await file.arrayBuffer())})));
    const result = await patchFirmware(sources, bundle);
    const rom = result.kind === 'rom';
    const links = rom
      ? result.files.map(({name, data}) => offer(name, data, 'application/octet-stream'))
      : [offer(UPDATE_NAME, result.output, 'audio/midi')];
    links.forEach(link => link.click());
    const names = links.map(link => link.download).join(' and ');
    status.textContent = rom
      ? `Your ROM image is ready. For Xenia, put ${names} in its ROM folder and move every other Microwave ROM image out of it.`
      : `Your update is ready. Send ${UPDATE_NAME} to the XT the way Waldorf’s update is sent.`;
  } catch (error) {
    status.dataset.error = 'true';
    status.textContent = error instanceof Error ? error.message : 'Could not patch the file. Please try again.';
  } finally {
    input.disabled = false;
    input.value = '';
  }
});
