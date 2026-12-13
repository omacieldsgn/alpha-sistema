@echo off
chcp 65001 >nul
title Alpha - publicar na Vercel
cd /d "%~dp0"
echo.
echo  Publicando o Alpha Sistema (GitHub -^> Vercel)...
echo.
where git >nul 2>&1 || (echo  Git nao encontrado neste computador. & goto erro)
if not exist ".git" (
  git init -q
  git remote add origin https://github.com/omacieldsgn/alpha-sistema.git
)
git config user.name >nul 2>&1 || git config user.name "Alpha Sistema"
git config user.email >nul 2>&1 || git config user.email "omacieldsgn@users.noreply.github.com"
git symbolic-ref HEAD refs/heads/main
echo  1/4 Buscando a versao que esta no GitHub...
git fetch -q origin main || goto erro
git update-ref refs/heads/main refs/remotes/origin/main || goto erro
git reset -q
echo  2/4 Juntando as alteracoes desta pasta...
rem --ignore-removal: nunca apaga do GitHub um arquivo que nao esteja aqui
git add --ignore-removal . || goto erro
echo  3/4 Registrando...
git commit -q -m "Atualiza sistema (publicado pelo PUBLICAR-NA-VERCEL)" || echo     (nada novo para enviar)
echo  4/4 Enviando para o GitHub (se abrir uma janela do GitHub, faca login)...
git push -q origin main || goto erro
echo.
echo  ==========================================================
echo   PRONTO! Em 1 a 2 minutos o site na Vercel estara atualizado.
echo  ==========================================================
echo.
pause
exit /b 0
:erro
echo.
echo  Algo deu errado. Tire um print desta janela e mande para o Claude.
echo.
pause
exit /b 1
