#!/usr/bin/env bash
set -e

B=src/main/java/dev/orimind/kinetic
R=src/main/resources
A=$R/assets/kineticfirstperson
mkdir -p $B/config $B/physics $B/anim $B/render $B/mixin $B/gui/widget $A/kinetic_animations

cat > $A/kinetic_animations/default_consume.json <<'KEOF'
{
  "loop": true,
  "duration": 1.2,
  "channels": {
    "pos_z":     [[0.0, 0.0], [0.18, 0.18], [0.3, 0.14], [0.45, 0.18], [0.6, 0.14], [0.75, 0.18], [0.9, 0.14], [1.05, 0.08], [1.2, 0.0]],
    "pos_y":     [[0.0, 0.0], [0.18, 0.10], [0.3, 0.07], [0.45, 0.10], [0.6, 0.07], [0.75, 0.10], [0.9, 0.07], [1.05, 0.03], [1.2, 0.0]],
    "pos_x":     [[0.0, 0.0], [0.18, -0.06], [1.05, -0.06], [1.2, 0.0]],
    "rot_pitch": [[0.0, 0.0], [0.18, -0.35], [0.3, -0.18], [0.45, -0.35], [0.6, -0.18], [0.75, -0.35], [0.9, -0.18], [1.05, -0.10], [1.2, 0.0]],
    "rot_yaw":   [[0.0, 0.0], [0.18, 0.20], [1.05, 0.20], [1.2, 0.0]]
  }
}
KEOF

cat > $B/KineticFirstPerson.java <<'KEOF'
package dev.orimind.kinetic;

import net.fabricmc.api.ModInitializer;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public final class KineticFirstPerson implements ModInitializer {
    public static final String MOD_ID = "kineticfirstperson";
    public static final Logger LOGGER = LoggerFactory.getLogger(MOD_ID);

    @Override
    public void onInitialize() {
        LOGGER.info("Kinetic First Person loaded.");
    }
}
KEOF

cat > $B/KineticFirstPersonClient.java <<'KEOF'
package dev.orimind.kinetic;

import dev.orimind.kinetic.anim.AnimationLoader;
import dev.orimind.kinetic.config.KineticConfig;
import dev.orimind.kinetic.config.KineticConfigManager;
import dev.orimind.kinetic.gui.KineticScreen;
import dev.orimind.kinetic.physics.HandPhysicsEngine;
import dev.orimind.kinetic.render.FirstPersonTransform;
import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.fabric.api.client.command.v2.ClientCommandManager;
import net.fabricmc.fabric.api.client.command.v2.ClientCommandRegistrationCallback;
import net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientTickEvents;
import net.fabricmc.fabric.api.client.keybinding.v1.KeyBindingHelper;
import net.fabricmc.fabric.api.event.player.AttackBlockCallback;
import net.fabricmc.fabric.api.event.player.AttackEntityCallback;
import net.fabricmc.fabric.api.resource.ResourceManagerHelper;
import net.minecraft.client.option.KeyBinding;
import net.minecraft.client.util.InputUtil;
import net.minecraft.resource.ResourceType;
import net.minecraft.util.ActionResult;
import net.minecraft.util.Identifier;
import org.lwjgl.glfw.GLFW;

public final class KineticFirstPersonClient implements ClientModInitializer {

    private static KineticConfigManager CONFIG_MANAGER;
    private static HandPhysicsEngine ENGINE;
    private static FirstPersonTransform TRANSFORM;
    private static KeyBinding OPEN_GUI;
    private static boolean externalOverride = false;
    private static boolean openGuiNextTick = false;

    public static KineticConfig config() { return CONFIG_MANAGER.get(); }
    public static KineticConfigManager configManager() { return CONFIG_MANAGER; }
    public static HandPhysicsEngine engine() { return ENGINE; }
    public static FirstPersonTransform transform() { return TRANSFORM; }

    public static boolean active() {
        return CONFIG_MANAGER != null && config().enabled && !externalOverride;
    }

    public static void setExternalOverride(boolean v) { externalOverride = v; }
    public static void clearExternalOverride() { externalOverride = false; }

    @Override
    public void onInitializeClient() {
        CONFIG_MANAGER = new KineticConfigManager();
        CONFIG_MANAGER.loadOrCreate();
        ENGINE = new HandPhysicsEngine();
        TRANSFORM = new FirstPersonTransform();

        ResourceManagerHelper.get(ResourceType.CLIENT_RESOURCES).registerReloadListener(new AnimationLoader());

        KeyBinding.Category category = KeyBinding.Category.create(Identifier.of(KineticFirstPerson.MOD_ID, "general"));
        OPEN_GUI = KeyBindingHelper.registerKeyBinding(new KeyBinding(
                "key.kineticfirstperson.open_gui",
                InputUtil.Type.KEYSYM,
                GLFW.GLFW_KEY_F8,
                category));

        ClientCommandRegistrationCallback.EVENT.register((dispatcher, registryAccess) ->
                dispatcher.register(ClientCommandManager.literal("kinetic").executes(c -> {
                    openGuiNextTick = true;
                    return 1;
                })));

        ClientTickEvents.END_CLIENT_TICK.register(client -> {
            while (OPEN_GUI.wasPressed()) {
                if (client.currentScreen == null) client.setScreen(new KineticScreen(null));
            }
            if (openGuiNextTick && client.currentScreen == null) {
                openGuiNextTick = false;
                client.setScreen(new KineticScreen(null));
            }
        });

        AttackEntityCallback.EVENT.register((player, world, hand, entity, hitResult) -> {
            if (world.isClient()) ENGINE.applyAttackImpulse(0.08f);
            return ActionResult.PASS;
        });
        AttackBlockCallback.EVENT.register((player, world, hand, pos, direction) -> {
            if (world.isClient()) ENGINE.applyAttackImpulse(0.03f);
            return ActionResult.PASS;
        });

        KineticFirstPerson
