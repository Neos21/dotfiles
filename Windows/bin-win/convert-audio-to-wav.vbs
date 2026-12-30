Option Explicit

' ================================================================================
' Convert Audio ランチャー
' 
' 本 VBScript に DnD があればそのファイルを対象に、なければ本 VBScript があるフォルダのファイルを一括で Wav に変換する
' ================================================================================

' GitBash なら PATH が通っているので Node.js スクリプトへのフルパスは指定しなくて良い
Dim params : params = "convert-audio.js --pause --to-wav --"

' DnD されたファイルがあればスペースを付与しダブルクォートで囲んでファイル名を渡す
Dim file
For Each file In WScript.Arguments
  params = params & " """ & file & """"
Next

' GitBash 経由で実行する
WScript.CreateObject("WScript.Shell").Run "C:\git-sdk-64\usr\bin\mintty.exe --icon C:\git-sdk-64\git-bash.exe --exec '/usr/bin/bash' --login -i -c '" & params & "'"
