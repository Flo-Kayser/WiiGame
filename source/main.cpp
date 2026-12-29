#include <grrlib.h>
#include <ogc/system.h>
#include <wiiuse/wpad.h>

namespace {

void draw_screen(const bool player_one_ready, const bool player_two_ready) {
    GRRLIB_FillScreen(0x10243BFF);

    GRRLIB_PrintfSystemFont(40, 30, "Wii Party Foundation", 24, 0xFFFFFFFF);
    GRRLIB_PrintfSystemFont(40, 75, "Each player presses A to toggle their own status.", 14, 0xFFFFFFFF);

    GRRLIB_PrintfSystemFont(60, 145, "PLAYER 1", 20, 0xFFFFFFFF);
    GRRLIB_PrintfSystemFont(
        60, 185, player_one_ready ? "READY" : "WAITING - press A", 18,
        player_one_ready ? 0x00FF00FF : 0xFFFF00FF
    );

    GRRLIB_PrintfSystemFont(360, 145, "PLAYER 2", 20, 0xFFFFFFFF);
    GRRLIB_PrintfSystemFont(
        360, 185, player_two_ready ? "READY" : "WAITING - press A", 18,
        player_two_ready ? 0x00FF00FF : 0xFFFF00FF
    );

    const char *footer = (player_one_ready && player_two_ready)
        ? "Both players are ready!"
        : "Press HOME on either remote to quit.";
    GRRLIB_PrintfSystemFont(150, 390, footer, 14, 0xFFFFFFFF);
    GRRLIB_Render();
}

} // namespace

int main(int, char **) {
    if (GRRLIB_Init() != 0) {
        return 1;
    }

    WPAD_Init();
    WPAD_SetDataFormat(WPAD_CHAN_0, WPAD_FMT_BTNS);
    WPAD_SetDataFormat(WPAD_CHAN_1, WPAD_FMT_BTNS);

    bool player_one_ready = false;
    bool player_two_ready = false;

    while (SYS_MainLoop()) {
        WPAD_ScanPads();

        const u32 player_one_down = WPAD_ButtonsDown(WPAD_CHAN_0);
        const u32 player_two_down = WPAD_ButtonsDown(WPAD_CHAN_1);

        if (player_one_down & WPAD_BUTTON_A) {
            player_one_ready = !player_one_ready;
        }
        if (player_two_down & WPAD_BUTTON_A) {
            player_two_ready = !player_two_ready;
        }
        if ((player_one_down | player_two_down) & WPAD_BUTTON_HOME) {
            break;
        }

        draw_screen(player_one_ready, player_two_ready);
    }

    GRRLIB_Exit();
    return 0;
}
