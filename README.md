# yorha-extras

Complemento de los themes [yorha](https://github.com/BrunoEmaSN/omarchy-yorha-theme) y
[yorha-dark](https://github.com/BrunoEmaSN/omarchy-yorha-dark-theme) para Omarchy.
Lo que un theme no puede llevar adentro:

- Pantalla de desbloqueo (Plymouth) distinta para cada modo, que cambia sola al cambiar de theme.
- Layout de Hyprlock estilo YoRHa.
- Tema GTK (Nautilus y apps GTK) claro/oscuro.
- Login de SDDM (opcional) y config de fastfetch (opcional).

## Instalación

    omarchy-theme-install https://github.com/BrunoEmaSN/omarchy-yorha-theme
    omarchy-theme-install https://github.com/BrunoEmaSN/omarchy-yorha-dark-theme
    git clone https://github.com/TU_USUARIO/yorha-extras && cd yorha-extras
    ./install.sh

Cada parte pregunta antes de instalarse y hace backup (`.yorha-bak`) de lo que reemplaza.

## Qué toca el sistema

- Crea el theme de Plymouth `omarchy-nier` y regenera el initramfs en cada cambio de modo (tarda un rato; no apagues mientras corre `mkinitcpio`).
- Opcional: regla de sudoers que permite **solo** `yorha-unlock-apply yorha|yorha-dark` sin contraseña. Si la rechazás, el unlock se aplica a mano con `sudo yorha-unlock-apply yorha-dark`.
- El menú *Style > Unlock* de Omarchy cambia a otro theme de Plymouth y deshace esto.
- Probado en Omarchy 3.8.4. Dependencias: imagemagick, Papirus, JetBrainsMono Nerd Font.

NieR:Automata y YoRHa son propiedad de Square Enix y PlatinumGames. Trabajo de fans, sin fines de lucro; si sos titular de los derechos y querés que algo se retire, abrí un issue. Archivos de configuración bajo licencia MIT.
