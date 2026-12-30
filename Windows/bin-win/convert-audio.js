#!/usr/bin/env node

// ================================================================================
// カレントディレクトリ直下のファイル・もしくは指定ファイルを音声ファイルに変換する
// ================================================================================

const fs                  = require('node:fs');
const path                = require('node:path');
const { spawnSync }       = require('node:child_process');
const { createInterface } = require('node:readline');

/** デフォルトでは MP3 に変換するが `--to-wav` オプションがあれば Wav に変換する */
let toWavMode = false;
/** `--pause` を指定されたら終了時に止まる */
let isPauseMode = false;
let hasParseOptions = true;
// オプション引数を解析し、ファイル指定があれば対象に追加する
const files = [];
for(const arg of process.argv.slice(2)) {
  if(!hasParseOptions || !arg.startsWith('-')) files.push(arg);
  else if(arg === '--') hasParseOptions = false;
  else if(arg === '--to-wav') toWavMode = true;
  else if(arg === '--pause') isPauseMode = true;
  else {
    console.error(`不明なオプション : ${arg}`);
    process.exit(1);
  }
}

/** 変換後の拡張子 */
const extension    = toWavMode ? '.wav'                : '.mp3';
/** `ffmpeg` の変換オプション */
const audioOptions = toWavMode ? ['-c:a', 'pcm_s16le'] : ['-c:a', 'libmp3lame', '-ac', '2', '-b:a', '192k'];

// 引数でファイル指定がなければカレントディレクトリ直下の特定拡張子のファイルを変換対象として拾い上げる
if(files.length === 0) {
  const targetExtensions = ['.mp4', '.m4v', '.mkv', '.webm', '.flac', toWavMode ? '.mp3' : '.wav'];
  for(const entry of fs.readdirSync('.', { withFileTypes: true })) {
    if(entry.isFile() && targetExtensions.includes(path.extname(entry.name).toLowerCase())) files.push(entry.name);
  }
}

// 変換できた件数をカウントする
let converted = 0;
let skipped   = 0;
let failed    = 0;
for(const file of files) {
  const input = path.resolve(file);
  if(!fs.statSync(input, { throwIfNoEntry: false })?.isFile()) {
    console.error(`入力ファイルが見つかりません : ${input}`);
    failed++;
    continue;
  }
  
  const { dir, name } = path.parse(input);
  /** 変換後のファイル名 */
  const output = path.join(dir, `_${name}${extension}`);
  if(fs.existsSync(output)) {
    console.log(`スキップ : ${input} → ${output} は既に存在します`);
    skipped++;
    continue;
  }
  
  console.log(`変換 : ${input} → ${output}`);
  const result = spawnSync('ffmpeg', [
    '-hide_banner',
    '-loglevel', 'error',
    '-stats',
    '-nostdin',
    '-n',  // 出力ファイルの上書きが発生しないようにする
    '-i', input,
    '-vn',
    '-ar', '44100',
    ...audioOptions,
    output
  ], { stdio: 'inherit' });
  
  if(result.error != null) {
    console.error(`ffmpeg を起動できません : ${result.error.message}`);
    process.exitCode = 1;
    break;
  }
  
  if(result.status === 0) converted++;
  else failed++;
}

console.log(`成功 ${converted} 件 / スキップ ${skipped} 件 / 失敗 ${failed} 件`);
if(failed > 0) process.exitCode = 1;
if(isPauseMode) {
  const readLine = createInterface({ input: process.stdin, output: process.stdout });
  readLine.question('Enter キーで閉じます…', () => readLine.close());
}
