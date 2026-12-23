const path = require('node:path');

// Treat client filenames as untrusted display metadata. Physical files use generated IDs.
function uploadedFilename(value, fallback = 'tai-lieu') {
  if (typeof value !== 'string') return fallback;
  const normalized = value.normalize('NFC');
  const basename = path.posix.basename(normalized.replace(/\\/g, '/'))
    .replace(/[\x00-\x1f\x7f]/g, '')
    .trim();
  if (!basename || basename === '.' || basename === '..') return fallback;

  const extension = path.extname(basename);
  const stem = extension ? basename.slice(0, -extension.length) : basename;
  const extChars = Array.from(extension);
  const maxStemLength = Math.max(1, 255 - extChars.length);
  return `${Array.from(stem).slice(0, maxStemLength).join('')}${extension}`;
}

module.exports = uploadedFilename;
