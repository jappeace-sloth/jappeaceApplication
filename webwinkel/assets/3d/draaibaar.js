// Turns each "button[data-model]" on a blog page into a 3D viewer.
//
// Decision: the viewer (290 kB compressed) and the model (2 to 3 MB) load
// after a click, not with the page, so the article stays fast on a phone.
// Both scripts are served from here instead of a CDN, so the viewer adds no
// third party to the page.
const viewerScript = '/assets/3d/model-viewer-4.4.0-9fc5a8ed24.js';
const meshDecoderScript = '/assets/3d/meshopt-decoder-0.22.0-2cc4d9d424.js';

function createViewer(ModelViewerElement, button) {
  const viewer = new ModelViewerElement();
  viewer.alt = button.dataset.alt;
  viewer.cameraControls = true;
  viewer.cameraOrbit = button.dataset.orbit;
  viewer.autoRotate = !matchMedia('(prefers-reduced-motion: reduce)').matches;
  viewer.interactionPrompt = 'none';
  viewer.shadowIntensity = 1;
  viewer.loading = 'eager';
  // Vertical swipes keep scrolling the page.
  viewer.touchAction = 'pan-y';
  viewer.a11y = { 'interaction-prompt': 'Sleep of gebruik de pijltjestoetsen om te draaien' };
  return viewer;
}

function modelLoaded(viewer) {
  return new Promise((resolve, reject) => {
    viewer.addEventListener('load', resolve, { once: true });
    viewer.addEventListener('error', (event) => reject(event.detail), { once: true });
  });
}

// Decision: a failed download offers a page reload instead of a second
// attempt. model-viewer 4.4.0 keeps a failed model or decoder in its cache,
// so trying the same address again fails without a request.
function offerReload(button) {
  button.disabled = false;
  button.textContent = 'Mislukt, probeer opnieuw';
  button.addEventListener('click', () => location.reload(), { once: true });
}

async function showModel(button) {
  button.disabled = true;
  button.textContent = 'Laden…';
  let viewer;
  try {
    const { ModelViewerElement } = await import(viewerScript);
    ModelViewerElement.meshoptDecoderLocation = meshDecoderScript;
    viewer = createViewer(ModelViewerElement, button);
    const loaded = modelLoaded(viewer);
    viewer.src = button.dataset.model;
    button.before(viewer);
    await loaded;
    button.parentElement.querySelector('img').remove();
    button.remove();
    viewer.focus();
  } catch (error) {
    viewer?.remove();
    offerReload(button);
    throw error;
  }
}

for (const button of document.querySelectorAll('button[data-model]')) {
  button.hidden = false;
  button.addEventListener('click', () => showModel(button), { once: true });
}
