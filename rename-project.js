const fs = require('fs');
const path = require('path');

const IGNORE_DIRS = ['.git', 'node_modules', '.next', 'dist', '.gemini', 'package-lock.json'];
const ALLOWED_EXTS = ['.ts', '.tsx', '.mjs', '.js', '.jsx', '.json', '.md', '.sql', '.css'];

function walkDir(dir, callback) {
  fs.readdirSync(dir).forEach(f => {
    const dirPath = path.join(dir, f);
    const isDirectory = fs.statSync(dirPath).isDirectory();
    
    if (IGNORE_DIRS.includes(f)) return;
    
    if (isDirectory) {
      walkDir(dirPath, callback);
    } else {
      const ext = path.extname(f);
      if (ALLOWED_EXTS.includes(ext) || f === '.env' || f === '.env.local') {
        callback(dirPath);
      }
    }
  });
}

let modifiedFiles = 0;

walkDir(__dirname, (filePath) => {
  // Prevent modifying this script itself
  if (filePath.endsWith('rename-project.js')) return;

  try {
    let content = fs.readFileSync(filePath, 'utf8');
    let original = content;

    // 1. Exact match "AdaptIQ" -> "Style Learning"
    content = content.replace(/AdaptIQ/g, 'Style Learning');
    
    // 2. Exact match "adaptIQ" -> "Style Learning"
    content = content.replace(/adaptIQ/g, 'Style Learning');
    
    // 3. Lowercase "adaptiq" -> "style_learning" (Useful for localStorage keys "adaptiq_...")
    content = content.replace(/adaptiq/g, 'style_learning');
    
    // 4. "AdaptIq" if someone typed it weirdly  
    content = content.replace(/AdaptIq/g, 'Style Learning');

    if (content !== original) {
      fs.writeFileSync(filePath, content, 'utf8');
      console.log(`Updated: ${filePath.replace(__dirname, '')}`);
      modifiedFiles++;
    }
  } catch (err) {
    // Ignore read errors
  }
});

console.log(`\nSuccessfully rebranded ${modifiedFiles} files to 'Style Learning'!`);
