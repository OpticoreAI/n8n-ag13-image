# Imagem n8n para AG-13

Esta imagem fixa o n8n em `2.39.5` e adiciona `ffmpeg` e `ffprobe` estáticos. Não contém variáveis, credenciais ou arquivos da Opticore.

## Publicar no GitHub Container Registry

1. No GitHub da organização OpticoreAI, crie o repositório `n8n-ag13-image` como público.
2. Faça upload do conteúdo deste pacote mantendo a pasta `.github/workflows/`.
3. Confirme o commit na branch `main`.
4. Abra a aba **Actions** e acompanhe o workflow **Publicar imagem n8n AG-13** até concluir em verde.
5. A imagem publicada será `ghcr.io/opticoreai/n8n-ag13-image:2.39.5-ffprobe9.0.1`.

## Uso no EasyPanel

No serviço n8n, abra **Fonte**, escolha **Imagem Docker** e use a imagem publicada acima. Como esta é uma fonte de imagem, o EasyPanel não executará um build usando as variáveis de ambiente do n8n.
