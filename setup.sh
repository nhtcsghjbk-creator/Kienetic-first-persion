#!/usr/bin/env bash
set -e

B=src/main/java/dev/orimind/kinetic
R=src/main/resources
A=$R/assets/kineticfirstperson
mkdir -p $B/config $B/physics $B/anim $B/render $B/mixin $B/gui/widget $A/lang $A/kinetic_animations

cat > settings.gradle <<'KEOF'
pluginManagement {
    repositories {
        maven { name = 'Fabric'; url = 'https://maven.fabricmc.net/' }
        gradlePluginPortal()
    }
}
rootProject.name = 'kineticfirstperson'
KEOF

cat > gradle.properties <<'KEOF'
org.gradle.jvmargs=-Xmx2G
mod_version=1.0.0
maven_group=dev.orimind.kinetic
archives_base_name=kineticfirstperson
minecraft_version=1.21.11
yarn_mappings=1.21.11+build.6
loader_version=0.20.1
fabric_version=0.141.7+1.21.11
modmenu_version=17.0.1
KEOF

cat > build.gradle <<'KEOF'
plugins {
    id 'fabric-loom' version '1.14-SNAPSHOT'
    id 'java'
}

version = project.mod_version
group = project.maven_group
base { archivesName = project.archives_base_name }

repositories {
    maven { name = 'Terraformers'; url = 'https://maven.terraformersmc.com/' }
}

dependencies {
    minecraft "com.mojang:minecraft:${project.minecraft_version}"
    mappings "net.fabricmc:yarn:${project.yarn_mappings}:v2"
    modImplementation "net.fabricmc:fabric-loader:${project.loader_version}"
    modImplementation "net.fabricmc.fabric-api:fabric-api:${project.fabric_version}"
    modImplementation "com.terraformersmc:modmenu:${project.modmenu_version}"
}

java {
    toolchain { languageVersion = JavaLanguageVersion.of(21) }
    sourceCompatibility = JavaVersion.VERSION_21
    targetCompatibility = JavaVersion.VERSION_21
}

tasks.withType(JavaCompile).configureEach {
    it.options.release = 21
    it.options.encoding = 'UTF-8'
}

processResources {
    inputs.property 'version', project.version
    filesMatching('fabric.mod.json') {
        expand 'version': project.version
    }
}
KEOF

cat > $R/fabric.mod.json <<'KEOF'
{
  "schemaVersion": 1,
  "id": "kineticfirstperson",
  "version": "${version}",
  "name": "Kinetic First Person",
  "description": "Zero-allocation 6-DOF first-person hand physics and animation.",
  "authors": ["OriMind"],
  "license": "MIT",
  "environment": "client",
  "entrypoints": {
    "main": ["dev.orimind.kinetic.KineticFirstPerson"],
    "client": ["dev.orimind.kinetic.KineticFirstPersonClient"],
    "modmenu": ["dev.orimind.kinetic.gui.ModMenuIntegration"]
  },
  "mixins": ["kineticfirstperson.mixins.json"],
  "depends": {
    "fabricloader": ">=0.20.0",
    "fabric-api": ">=0.141.7",
    "minecraft": "~1.21.11",
    "java": ">=21"
  },
  "suggests": { "modmenu": ">=17.0.0" }
}
KEOF

cat > $R/kineticfirstperson.mixins.json <<'KEOF'
{
  "required": true,
  "minVersion": "0.8",
  "package": "dev.orimind.kinetic.mixin",
  "compatibilityLevel": "JAVA_21",
  "client": ["HeldItemRendererMixin", "GameRendererMixin"],
  "injectors": { "defaultRequire": 0 }
}
KEOF

cat > $A/lang/en_us.json <<'KEOF'
{
  "key.category.kineticfirstperson.general": "Kinetic First Person",
  "key.kineticfirstperson.open_gui": "Open Kinetic Menu",
  "kinetic.gui.title": "Kinetic First Person",
  "kinetic.tab.physics": "Hand Physics",
  "kinetic.tab.preview": "Animation Editor",
  "kinetic.tab.mixer": "Per-Item Mixer",
  "kinetic.tab.profiles": "Profiles",
  "kinetic.slider.hand_mass": "Hand Mass",
  "kinetic.slider.wrist_stiffness": "Wrist Stiffness",
  "kinetic.slider.damping": "Damping Ratio",
  "kinetic.slider.torque": "Mouse Torque",
  "kinetic.slider.landing": "Landing Impact",
  "kinetic.slider.bobbing": "Bobbing Scale",
  "kinetic.toggle.enabled": "Physics Enabled"
}
KEOF

cat > $A/kinetic_animations/default_idle.json <<'KEOF'
{
  "loop": true,
  "duration": 2.8,
  "channels": {
    "pos_y":     [[0.0, 0.0], [1.4, -0.012], [2.8, 0.0]],
    "pos_x":     [[0.0, 0.0], [0.7, 0.004], [2.1, -0.004], [2.8, 0.0]],
    "rot_roll":  [[0.0, 0.0], [1.4, 0.025], [2.8, 0.0]],
    "rot_pitch": [[0.0, 0.0], [1.4, -0.015], [2.8, 0.0]]
  }
}
KEOF

cat > $A/kinetic_animations/default_sword.json <<'KEOF'
{
  "loop": true,
  "duration": 1.6,
  "channels": {
    "pos_x":     [[0.0, 0.0], [0.10, 0.12], [0.22, -0.18], [0.40, 0.0], [0.80, 0.0], [0.92, -0.10], [1.05, 0.16], [1.25, 0.0], [1.6, 0.0]],
    "pos_y":     [[0.0, 0.0], [0.10, 0.04], [0.22, -0.06], [0.40, 0.0], [0.80, 0.0], [0.92, 0.10], [1.05, -0.12], [1.25, 0.0], [1.6, 0.0]],
    "pos_z":     [[0.0, 0.0], [0.10, 0.06], [0.22, -0.10], [0.40, 0.0], [0.80, 0.0], [0.92, 0.06], [1.05, -0.10], [1.25, 0.0], [1.6, 0.0]],
    "rot_yaw":   [[0.0, 0.0], [0.10, 0.60], [0.22, -0.90], [0.40, 0.0], [0.80, 0.0], [0.92, -0.50], [1.05, 0.80], [1.25, 0.0], [1.6, 0.0]],
    "rot_pitch": [[0.0, 0.0], [0.10, -0.25], [0.22, 0.35], [0.40, 0.0], [0.80, 0.0], [0.92, -0.60], [1.05, 0.70], [1.25, 0.0], [1.6, 0.0]],
    "rot_roll":  [[0.0, 0.0], [0.10, 0.30], [0.22, -0.40], [0.40, 0.0], [0.80, 0.0], [0.92, 0.45], [1.05, -0.55], [1.25, 0.0], [1.6, 0.0]]
  }
}
KEOF

cat > $A/kinetic_animations/default_pickaxe.json <<'KEOF'
{
  "loop": true,
  "duration": 0.5,
  "channels": {
    "pos_y":     [[0.0, 0.0], [0.12, 0.14], [0.22, -0.10], [0.26, -0.08], [0.29, -0.11], [0.32, -0.09], [0.5, 0.0]],
    "pos_z":     [[0.0, 0.0], [0.12, 0.05], [0.22, -0.12], [0.5, 0.0]],
    "pos_x":     [[0.0, 0.0], [0.24, 0.012], [0.27, -0.012], [0.30, 0.008], [0.33, 0.0], [0.5, 0.0]],
    "rot_pitch": [[0.0, 0.0], [0.12, -0.75], [0.22, 0.55], [0.5, 0.0]],
    "rot_roll":  [[0.0, 0.0], [0.12, 0.18], [0.22, -0.12], [0.5, 0.0]]
  }
}
KEOF

cat > $A/kinetic_animations/default_bow.json <<'KEOF'
{
  "loop": true,
  "duration": 2.2,
  "channels": {
    "pos_z":     [[0.0, 0.0], [0.9, 0.16], [1.8, 0.16], [1.85, -0.10], [2.0, 0.0], [2.2, 0.0]],
    "pos_x":     [[0.0, 0.0], [0.9, -0.05], [1.26, -0.046], [1.32, -0.054], [1.38, -0.047], [1.44, -0.053], [1.8, -0.05], [1.85, 0.04], [2.0, 0.0], [2.2, 0.0]],
    "pos_y":     [[0.0, 0.0], [0.9, 0.02], [1.8, 0.02], [1.85, 0.05], [2.0, 0.0], [2.2, 0.0]],
    "rot_pitch": [[0.0, 0.0], [0.9, 0.10], [1.8, 0.10], [1.85, -0.30], [2.0, 0.0], [2.2, 0.0]],
    "rot_yaw":   [[0.0, 0.0], [0.9, -0.22], [1.8, -0.22], [1.85, 0.08], [2.0, 0.0], [2.2, 0.0]],
    "rot_roll":  [[0.0, 0.0], [0.9, 0.06], [1.26, 0.075], [1.32, 0.05], [1.38, 0.072], [1.8, 0.06], [1.85, -0.12], [2.0, 0.0], [2.2, 0.0]]
  }
}
KEOF

cat > $A/kinetic_animations/default_shield.json <<'KEOF'
{
  "loop": true,
  "duration": 2.4,
  "channels": {
    "pos_x":     [[0.0, 0.0], [0.18, -0.10], [0.36, -0.08], [2.4, -0.08]],
    "pos_y":     [[0.0, -0.06], [0.18, 0.04], [0.36, 0.0], [2.4, 0.0]],
    "pos_z":     [[0.0, 0.10], [0.18, -0.04], [0.36, -0.02], [1.6, -0.02], [1.66, 0.10], [1.78, -0.03], [1.9, -0.02], [2.4, -0.02]],
    "rot_pitch": [[0.0, 0.35], [0.18, -0.12], [0.36, -0.08], [1.6, -0.08], [1.66, 0.22], [1.78, -0.10], [1.9, -0.08], [2.4, -0.08]],
    "rot_yaw":   [[0.0, 0.0], [0.18, 0.22], [0.36, 0.18], [2.4, 0.18]],
    "rot_roll":  [[0.0, 0.0], [0.18, -0.10], [0.36, -0.06], [2.4, -0.06]]
  }
}
KEOF

cat > $A/kinetic_animations/default_trident.json <<'KEOF'
{
  "loop": true,
  "duration": 2.0,
  "channels": {
    "pos_z":     [[0.0, 0.0], [0.10, -0.08], [0.20, 0.26], [0.34, 0.0], [0.9, 0.0], [1.05, 0.14], [1.2, -0.30], [1.45, 0.0], [2.0, 0.0]],
    "pos_y":     [[0.0, 0.0], [0.10, -0.04], [0.20, 0.03], [0.34, 0.0], [1.05, 0.22], [1.2, -0.08], [1.45, 0.0], [2.0, 0.0]],
    "pos_x":     [[0.0, 0.0], [0.20, 0.02], [0.34, 0.0], [1.6, 0.05], [1.7, -0.05], [1.8, 0.03], [1.9, 0.0], [2.0, 0.0]],
    "rot_pitch": [[0.0, 0.0], [0.10, 0.30], [0.20, -0.55], [0.34, 0.0], [1.05, -0.80], [1.2, 0.60], [1.45, 0.0], [2.0, 0.0]],
    "rot_roll":  [[0.0, 0.0], [1.5, 0.0], [1.6, 2.09], [1.7, 4.18], [1.8, 6.10], [1.9, 6.28], [2.0, 0.0]],
    "rot_yaw":   [[0.0, 0.0], [0.20, -0.14], [0.34, 0.0], [2.0, 0.0]]
  }
}
KEOF

cat > $A/kinetic_animations/default_fishing.json <<'KEOF'
{
  "loop": true,
  "duration": 2.6,
  "channels": {
    "pos_z":     [[0.0, 0.0], [0.08, -0.10], [0.18, 0.22], [0.34, 0.02], [2.0, 0.02], [2.08, -0.26], [2.2, 0.06], [2.4, 0.0], [2.6, 0.0]],
    "pos_y":     [[0.0, 0.0], [0.08, 0.06], [0.18, -0.04], [0.34, 0.0], [0.9, 0.012], [1.5, -0.012], [2.0, 0.0], [2.08, 0.10], [2.2, -0.03], [2.6, 0.0]],
    "pos_x":     [[0.0, 0.0], [0.9, 0.02], [1.5, -0.02], [2.0, 0.0], [2.08, -0.06], [2.2, 0.02], [2.6, 0.0]],
    "rot_pitch": [[0.0, 0.0], [0.08, -0.30], [0.18, 0.40], [0.34, 0.05], [2.0, 0.05], [2.08, -0.45], [2.2, 0.12], [2.6, 0.0]],
    "rot_roll":  [[0.0, 0.0], [0.9, 0.03], [1.5, -0.03], [2.0, 0.0], [2.6, 0.0]]
  }
}
KEOF

cat > $A/kinetic_animations/default_consume.json <<'KEOF'
{
  "loop": true,
  "duration": 1.2,
  "channels": {
    "pos_z":     [[0.0, 0.0], [0.18, 0.18], [0.3, 0.14], [0.45, 0.18], [0.6, 0.14], [0.75, 0.18], [0.9, 0.14], [1.05, 0.08], [1.2, 0.0]],
    "pos_y":     [[0.0, 0.0], [0.18, 0.10], [0.3, 0.07], [0.45, 0.10], [0.6, 0.07], [0.75, 0.10], [0.9, 0.07], [1.05, 0.03], [1.2, 0.0]],
    "pos_x":     [[0.0, 0.0], [0.18, -0.06], [1.05, -0.06], [1.2, 0.0]],
    "rot_pitch": [[0.0, 0.0], [0.18, -0.35], [0.3, -0.18], [0.45, -0.35], [0.6, -0.18], [0.75, -0.35], [0.9, -0.18], [1.05, -0.10], [1.2, 0.0]],
    "rot_yaw":   [[0.0, 0.0], [0.18, 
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

        KineticFirstPerson#!/usr/bin/env bash
set -e

B=src/main/java/dev/orimind/kinetic
mkdir -p $B/config $B/physics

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

        ResourceManagerHelper.get(ResourceType.CLIENT_RESOURCES)
                .registerReloadListener(new AnimationLoader());

        KeyBinding.Category category =
                KeyBinding.Category.create(Identifier.of(KineticFirstPerson.MOD_ID, "general"));
        OPEN_GUI = KeyBindingHelper.registerKeyBinding(new KeyBinding(
                "key.kineticfirstperson.open_gui",
                InputUtil.Type.KEYSYM,
                GLFW.GLFW_KEY_F8,
                category));

        ClientCommandRegistrationCallback.EVENT.register((dispatcher, access) ->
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

        AttackEntityCallback.EVENT.register((player, world, hand, entity, hit) -> {
            if (world.isClient()) ENGINE.applyAttackImpulse(0.08f);
            return ActionResult.PASS;
        });
        AttackBlockCallback.EVENT.register((player, world, hand, pos, dir) -> {
            if (world.isClient()) ENGINE.applyAttackImpulse(0.03f);
            return ActionResult.PASS;
        });

        KineticFirstPerson.LOGGER.info("Kinetic ready: F8 or /kinetic opens the menu.");
    }
}
KEOF

cat > $B/config/KineticConfig.java <<'KEOF'
package dev.orimind.kinetic.config;

import dev.orimind.kinetic.anim.ItemAnimationCategory;
import net.minecraft.item.ItemStack;
import net.minecraft.registry.Registries;

import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;

public final class KineticConfig {

    public boolean enabled = true;
    public float handMass = 1.0f;
    public float wristStiffness = 120f;
    public float dampingRatio = 0.65f;
    public float mouseTorque = 1.0f;
    public float landingImpact = 1.0f;
    public float bobbingScale = 1.0f;
    public float previewScale = 1.0f;

    public Map<String, String> itemOverrides = new HashMap<>();
    public Set<String> blacklist = new HashSet<>();

    public boolean isBlacklisted(ItemStack stack) {
        if (stack == null || stack.isEmpty() || blacklist.isEmpty()) return false;
        return blacklist.contains(Registries.ITEM.getId(stack.getItem()).toString());
    }

    public String resolveAnimation(ItemStack stack, ItemAnimationCategory category) {
        if (stack != null && !stack.isEmpty()) {
            String id = Registries.ITEM.getId(stack.getItem()).toString();
            String ov = itemOverrides.get(id);
            if (ov != null) return ov;
        }
        return category.defaultAnimation;
    }

    public void resetTunables() {
        enabled = true;
        handMass = 1.0f;
        wristStiffness = 120f;
        dampingRatio = 0.65f;
        mouseTorque = 1.0f;
        landingImpact = 1.0f;
        bobbingScale = 1.0f;
        previewScale = 1.0f;
    }
}
KEOF

cat > $B/config/KineticConfigManager.java <<'KEOF'
package dev.orimind.kinetic.config;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import net.fabricmc.loader.api.FabricLoader;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.Reader;
import java.io.Writer;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

public final class KineticConfigManager {

    private static final Logger LOGGER = LoggerFactory.getLogger("kineticfirstperson/config");
    private static final Gson GSON = new GsonBuilder().setPrettyPrinting().create();

    private final Path file;
    private KineticConfig config;

    public KineticConfigManager() {
        this.file = FabricLoader.getInstance().getConfigDir().resolve("kineticfirstperson.json");
    }

    public KineticConfig get() { return config; }

    public KineticConfig loadOrCreate() {
        if (Files.exists(file)) {
            try (Reader r = Files.newBufferedReader(file, StandardCharsets.UTF_8)) {
                config = GSON.fromJson(r, KineticConfig.class);
                if (config == null) config = new KineticConfig();
            } catch (Exception e) {
                LOGGER.error("Failed to read config, using defaults", e);
                config = new KineticConfig();
            }
        } else {
            config = new KineticConfig();
            save();
        }
        return config;
    }

    public void save() {
        try {
            Files.createDirectories(file.getParent());
            try (Writer w = Files.newBufferedWriter(file, StandardCharsets.UTF_8)) {
                GSON.toJson(config, w);
            }
        } catch (Exception e) {
            LOGGER.error("Failed to save config", e);
        }
    }

    public Path exportProfile(String name) {
        String safe = name.replaceAll("[^a-zA-Z0-9_-]", "_");
        Path out = file.getParent().resolve("kineticfirstperson_" + safe + ".json");
        try (Writer w = Files.newBufferedWriter(out, StandardCharsets.UTF_8)) {
            GSON.toJson(config, w);
        } catch (Exception e) {
            LOGGER.error("Failed to export profile", e);
        }
        return out;
    }
}
KEOF

cat > $B/physics/Spring.java <<'KEOF'
package dev.orimind.kinetic.physics;

public final class Spring {
    private Spring() {}

    public static void step(float[] out, float target, float stiffness, float dampingRatio, float dt) {
        final float x = out[0];
        final float v = out[1];
        final float c = 2.0f * dampingRatio * org.joml.Math.sqrt(stiffness);
        final float accel = -stiffness * (x - target) - c * v;
        final float nv = v + accel * dt;
        out[0] = x + nv * dt;
        out[1] = nv;
    }
}
KEOF

cat > $B/physics/PhysicsState.java <<'KEOF'
package dev.orimind.kinetic.physics;

import java.util.Arrays;

public final class PhysicsState {
    public final float[] posX = new float[2];
    public final float[] posY = new float[2];
    public final float[] posZ = new float[2];
    public final float[] rotPitch = new float[2];
    public final float[] rotYaw = new float[2];
    public final float[] rotRoll = new float[2];

    public final float[] itemX = new float[2];
    public final float[] itemY = new float[2];
    public final float[] itemZ = new float[2];
    public final float[] itemPitch = new float[2];
    public final float[] itemYaw = new float[2];
    public final float[] itemRoll = new float[2];

    public void reset() {
        Arrays.fill(posX, 0f);
        Arrays.fill(posY, 0f);
        Arrays.fill(posZ, 0f);
        Arrays.fill(rotPitch, 0f);
        Arrays.fill(rotYaw, 0f);
        Arrays.fill(rotRoll, 0f);
        Arrays.fill(itemX, 0f);
        Arrays.fill(itemY, 0f);
        Arrays.fill(itemZ, 0f);
        Arrays.fill(itemPitch, 0f);
        Arrays.fill(itemYaw, 0f);
        Arrays.fill(itemRoll, 0f);
    }
}
KEOF

cat > $B/physics/HandPhysicsEngine.java <<'KEOF'
package dev.orimind.kinetic.physics;

import dev.orimind.kinetic.KineticFirstPersonClient;
import dev.orimind.kinetic.anim.ItemAnimationCategory;
import dev.orimind.kinetic.config.KineticConfig;
import net.minecraft.client.network.ClientPlayerEntity;
import net.minecraft.item.ItemStack;

public final class HandPhysicsEngine {

    private static final float EPSILON = 1.0e-5f;
    private static final float MAX_DT = 0.05f;
    private static final float TWO_PI = (float) (Math.PI * 2.0);

    public final PhysicsState state = new PhysicsState();

    private long lastNanos = 0L;
    private float lastYaw = 0f;
    private float lastPitch = 0f;
    private boolean primed = false;

    private double lastX, lastY, lastZ;
    private float walkPhase = 0f;
    private boolean wasOnGround = true;
    private float lastFallVy = 0f;

    private float itemMassMul = 1f;
    private float itemStiffMul = 1f;

    public void resetState() {
        state.reset();
        primed = false;
        walkPhase = 0f;
    }

    public void setHeldItem(ItemStack stack, ItemAnimationCategory category) {
        this.itemMassMul = category.massMultiplier;
        this.itemStiffMul = category.stiffnessMultiplier;
    }

    public void update(ClientPlayerEntity player, float tickProgress) {
        final KineticConfig cfg = KineticFirstPersonClient.config();
        if (!cfg.enabled) return;

        final long now = System.nanoTime();
        float dt = lastNanos == 0L ? 1f / 60f : (now - lastNanos) / 1.0e9f;
        lastNanos = now;
        if (dt > MAX_DT) dt = MAX_DT;
        if (dt < EPSILON) return;

        final float mass = Math.max(0.05f, cfg.handMass * itemMassMul);
        final float kBase = cfg.wristStiffness * itemStiffMul;
        final float kPos = kBase / mass;
        final float kRot = (kBase * 1.35f) / mass;

        final float yaw = player.getYaw(tickProgress);
        final float pitch = player.getPitch(tickProgress);
        if (!primed) {
            lastYaw = yaw;
            lastPitch = pitch;
            primed = true;
            lastX = player.getX();
            lastY = player.getY();
            lastZ = player.getZ();
        }
        float dYaw = wrapDegrees(yaw - lastYaw);
        float dPitch = pitch - lastPitch;
        lastYaw = yaw;
        lastPitch = pitch;

        final float torque = cfg.mouseTorque;
        state.rotYaw[1] += -dYaw * torque * 0.010f;
        state.rotRoll[1] += dYaw * torque * 0.006f;
        state.rotPitch[1] += dPitch * torque * 0.010f;
        state.posX[1] += -dYaw * torque * 0.0012f;
        state.posY[1] += -dPitch * torque * 0.0012f;

        final double vx = (player.getX() - lastX) / dt;
        final double vy = (player.getY() - lastY) / dt;
        final double vz = (player.getZ() - lastZ) / dt;
        lastX = player.getX();
        lastY = player.getY();
        lastZ = player.getZ();

        final float horizSpeed = (float) Math.sqrt(vx * vx + vz * vz);
        final float bobScale = cfg.bobbingScale * (player.isSprinting() ? 1.6f : 1.0f);
        walkPhase += horizSpeed * dt * 7.0f;
        if (walkPhase > TWO_PI * 1024f) walkPhase -= TWO_PI * 1024f;

        final float bobX = org.joml.Math.sin(walkPhase) * 0.015f * bobScale;
        final float bobY = Math.abs(org.joml.Math.sin(walkPhase * 2f)) * -0.018f * bobScale;
        final float bobRoll = org.joml.Math.sin(walkPhase) * 0.05f * bobScale;

        final float yawRad = yaw * ((float) Math.PI / 180f);
        final float strafe = (float) (vx * org.joml.Math.cos(yawRad) - vz * org.joml.Math.sin(yawRad));
        final float strafeRoll = clamp(strafe * 0.05f, -0.25f, 0.25f);

        final float crouchY = player.isSneaking() ? -0.03f : 0f;
        final float crouchPitch = player.isSneaking() ? 0.12f : 0f;

        float zeta = cfg.dampingRatio;
        if (player.isTouchingWater()) zeta = Math.min(2.0f, zeta * 1.8f);

        final boolean onGround = player.isOnGround();
        if (!onGround) {
            lastFallVy = (float) vy;
            state.posY[1] += (float) (vy * 0.004f);
            state.rotPitch[1] += org.joml.Math.sin(walkPhase * 3.3f) * 0.004f
                    * Math.min(1f, Math.abs((float) vy));
        }
        if (onGround && !wasOnGround) {
            final float impact = clamp(-lastFallVy, 0f, 30f) * cfg.landingImpact * 0.01f;
            state.posY[1] -= impact;
            state.rotPitch[1] += impact * 0.6f;
        }
        wasOnGround = onGround;

        Spring.step(state.posX, bobX, kPos, zeta, dt);
        Spring.step(state.posY, bobY + crouchY, kPos, zeta, dt);
        Spring.step(state.posZ, 0f, kPos, zeta, dt);
        Spring.step(state.rotPitch, crouchPitch, kRot, zeta, dt);
        Spring.step(state.rotYaw, 0f, kRot, zeta, dt);
        Spring.step(state.rotRoll, bobRoll + strafeRoll, kRot, zeta, dt);

        final float kFollow = (kBase * 0.6f) / mass;
        final float followZeta = Math.max(0.35f, zeta * 0.8f);
        Spring.step(state.itemX, state.posX[0], kFollow, followZeta, dt);
        Spring.step(state.itemY, state.posY[0], kFollow, followZeta, dt);
        Spring.step(state.itemZ, state.posZ[0], kFollow, followZeta, dt);
        Spring.step(state.itemPitch, state.rotPitch[0], kFollow, followZeta, dt);
        Spring.step(state.itemYaw, state.rotYaw[0], kFollow, followZeta, dt);
        Spring.step(state.itemRoll, state.rotRoll[0], kFollow, followZeta, dt);
    }

    public void applyAttackImpulse(float strength) {
        state.posZ[1] += 0.9f * strength;
        state.rotPitch[1] -= 2.2f * strength;
        state.rotRoll[1] += 0.6f * strength;
    }

    private static float wrapDegrees(float d) {
        d %= 360f;
        if (d >= 180f) d -= 360f;
        if (d < -180f) d += 360f;
        return d;
    }

    private static float clamp(float v, float lo, float hi) {
        return v < lo ? lo : (v > hi ? hi : v);
    }
}
KEOF

echo "setup3.sh done"
