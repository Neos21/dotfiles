#!/usr/bin/env bash

# ================================================================================
# 指定された `.m3u8` を再エンコードせず、同じフォルダに `.mp4` として結合出力する
# ================================================================================

# `--pause` を指定されたら終了時に止まる
is_pause_mode=false
if [[ $1 == --pause ]]; then
  is_pause_mode=true
  shift
fi

# 終了時のステータスコード
status_code=0

if (( $# == 0 )); then
  echo '結合する .m3u8 ファイルを指定してください' >&2
  status_code=1
fi

for file in "$@"; do
  # DnD の Windows パスと GitBash の相対パスをどちらも絶対パスに揃える
  input=$(cygpath -am -- "$file") || { status_code=1; continue; }
  if [[ ! -f $input || ${input,,} != *.m3u8 ]]; then
    echo "有効な .m3u8 ファイルではありません : ${file}" >&2
    status_code=1
    continue
  fi
  
  output="${input%.*}.mp4"
  if [[ -e $output ]]; then
    echo "出力先が既に存在するためスキップ : ${output}"
    continue
  fi
  
  echo "結合 : ${input} → ${output}"
  if ! ffmpeg \
    -hide_banner \
    -loglevel error \
    -stats \
    -nostdin \
    -n \
    -protocol_whitelist file,http,https,tcp,tls \
    -allowed_extensions ALL \
    -i "$input" \
    -movflags faststart \
    -c copy \
    "${output}"; then
    echo "結合失敗 : ${input}" >&2
    status_code=1
  fi
done

if [[ $is_pause_mode == true ]]; then
  read -r -p 'Enter キーで閉じます…'
fi
exit "$status_code"
