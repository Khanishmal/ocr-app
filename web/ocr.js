// ocr.js
import Tesseract from 'tesseract.js';

export async function extractTextFromImage(imageBase64) {
  const result = await Tesseract.recognize(imageBase64, 'eng', {
    logger: m => console.log(m) // Optional: logs progress
  });
  return result.data.text;
}
