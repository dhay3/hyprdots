#define WLR_USE_UNSTABLE
#include <hyprland/src/plugins/PluginAPI.hpp>
#include <hyprland/src/desktop/state/FocusState.hpp>
#include <hyprland/src/desktop/view/window/Window.hpp>
#include <hyprland/src/desktop/view/window/WindowMetadata.hpp>
#include <hyprland/src/event/EventBus.hpp>
#include <hyprland/src/managers/fullscreen/FullscreenController.hpp>
#include <hyprland/src/managers/input/InputManager.hpp>
#include <hyprland/src/output/Monitor.hpp>
#include <hyprland/src/render/Renderer.hpp>
#include <hyprland/src/state/MonitorState.hpp>
#include <hyprland/src/state/MonitorQuery.hpp>

static void onMove(const Vector2D& point, Event::SCallbackInfo& info) {
    if (info.cancelled || !g_pInputManager || !g_pHyprRenderer)
        return;

    auto& constraints = g_pInputManager->pointerConstraints();
    // Preserve relative mouse input for camera control.
    if (!constraints.nativeActive() || constraints.locked() || !g_pHyprRenderer->shouldRenderCursor())
        return;

    const auto window = Desktop::focusState()->window();
    if (!window || !window->metadata().appID().starts_with("steam_app_"))
        return;
    const auto source = window->m_monitor.lock();
    if (!source || source->logicalBox().containsPoint(point))
        return;
    if (Fullscreen::controller()->getFullscreenWindow(source) != window)
        return;

    // Do not release in a gap between outputs or at the desktop perimeter.
    const auto target = State::monitorState()->query().vec(point).run();
    if (target && target != source && target->logicalBox().containsPoint(point))
        constraints.release();
}

APICALL EXPORT std::string PLUGIN_API_VERSION() { return HYPRLAND_API_VERSION; }
APICALL EXPORT PLUGIN_DESCRIPTION_INFO PLUGIN_INIT(HANDLE) {
    if (std::string_view(__hyprland_api_get_hash()) != __hyprland_api_get_client_hash())
        throw std::runtime_error("game-pointer: Hyprland ABI mismatch");
    static auto listener = Event::bus()->m_events.input.mouse.move.listen(onMove);
    return {"game-pointer", "Allow visible fullscreen Steam cursors to cross outputs", "local", "0.57.2-1"};
}
APICALL EXPORT void PLUGIN_EXIT() {}
