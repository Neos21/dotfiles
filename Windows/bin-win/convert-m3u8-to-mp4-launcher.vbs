Option Explicit

' ================================================================================
' Convert M3U8 To MP4 ランチャー
' 
' 本 VBScript に DnD された `.m3u8` ファイルを同じフォルダに結合出力する
' ================================================================================

' GitBash なら PATH が通っているので Bash スクリプトへのフルパスは指定しなくて良い
Dim params : params = "convert-m3u8-to-mp4.bash --pause"

' DnD されたファイルがあればスペースを付与しダブルクォートで囲んでファイル名を渡す
Dim file
For Each file In WScript.Arguments
  params = params & " """ & file & """"
Next

' GitBash 経由で実行する
WScript.CreateObject("WScript.Shell").Run "C:\git-sdk-64\usr\bin\mintty.exe --icon C:\git-sdk-64\git-bash.exe --exec '/usr/bin/bash' --login -i -c '" & params & "'"
