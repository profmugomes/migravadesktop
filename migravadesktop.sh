#!/bin/sh

# Copyright (c) 2026 Murilo Gomes <profmugomes.com.br>. All Rights Reserved.

# Licensed under the PolyForm Perimeter License 1.0.1.
# See LICENSE.md for details.

MIGRAVADESKTOP_VERSION=1.0.1

echo "Desenvolvido por Murilo Gomes <profmugomes.com.br>"
echo "Licença: PolyForm Perimeter License 1.0.1"
echo ""
echo "MiGravaDesktop $MIGRAVADESKTOP_VERSION"
echo ""

gravar_desktop() {
    # -------------- Configuração --------------
    OUTPUT_FILE="gravacao_$(date +%Y%m%d_%H%M%S).mp4"

    # Adicione a resolução do monitor e posição do monitor que deseja utilizar
    # Consulte através do comando:  xrandr | grep " connected"
    # Exemplo: se o VGA tem 1360x768 e está à direita de um painel 1360x768, use +1360,0
    INRES=""
    VGA_OFFSET="+0,0"

    # Ajuste a saída da resolução:
    OUTRES="1280x720"
    
    # Outros ajustes:
    FPS="15"
    GOP="30"
    GOPMIN="15"
    THREADS="2"
    CBR="3500k"
    QUALITY="ultrafast"
    AUDIO_RATE="48000"
    AUDIO_B="160k"

    # Substitua pelo nome exato do microfone e do audio desktop
    # Consulte através do comando: pactl list sources short
    MICROFONE_AUDIO_SRC=""
    AUDIO_DESKTOP_SRC=""
    
    # Volume
    VOLUME_MICROFONE=3.0
    # -------------- /Configuração --------------

    ffmpeg -f x11grab -s "$INRES" -r "$FPS" -i ":0.0${VGA_OFFSET}" \
        -f pulse -i "$AUDIO_DESKTOP_SRC" \
        -f pulse -i "$MICROFONE_AUDIO_SRC" \
        -filter_complex "[2:a]arnndn=m=arnndn-models/bd.rnnn,volume=$VOLUME_MICROFONE[audmic];[1:a][audmic]amix=inputs=2:duration=longest[aout]" \
        -map 0:v -map "[aout]" \
        -ac 2 -ar "$AUDIO_RATE" \
        -vcodec libx264 -g "$GOP" -keyint_min "$GOPMIN" \
        -b:v "$CBR" -minrate "$CBR" -maxrate "$CBR" -bufsize "$CBR" \
        -pix_fmt yuv420p -s "$OUTRES" -preset "$QUALITY" -tune film \
        -threads "$THREADS" \
        -acodec aac -b:a "$AUDIO_B" \
        "$OUTPUT_FILE"
}

gravar_desktop
