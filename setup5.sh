#!/usr/bin/env bash
set -e

B=src/main/java/dev/orimind/kinetic
R=src/main/resources
mkdir -p $B/gui

cat > build.gradle <<'KEOF'
plugins {
    id 'fabric-loom' version '1.14-SNAPSHOT'
    id 'java'
}

version = project.mod_version
group = project.maven_group
base { archivesName = project.archives_base_name }

repositories {
    maven { name = 'Fabric'; url = 'https://maven.fabricmc.net/' }
}

dependencies {
    minecraft "com.mojang:minecraft:${project.minecraft_version}"
    mappings "net.fabricmc:yarn:${project.yarn_mappings}:v2"
    modImplementation "net.fabricmc:fabric-loader:${project.loader_version}"
    modImplementation "net.fabricmc.fabric-api:fabric-api:${project.fabric_version}"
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
  "description": "Client-side first-person hand physics and animation for Fabric 1.21.11.",
  "authors": ["OriMind"],
  "license": "MIT",
  "environment": "client",
  "entrypoints": {
    "main": ["dev.orimind.kinetic.KineticFirstPerson"],
    "client": ["dev.orimind.kinetic.KineticFirstPersonClient"]
  },
  "mixins": ["kineticfirstperson.mixins.json"],
  "depends": {
    "fabricloader": ">=0.20.0",
    "fabric-api": ">=0.141.7",
    "minecraft": "~1.21.11",
    "java": ">=21"
  }
}
KEOF

rm -f $B/gui/ModMenuIntegration.java

cat > $B/gui/Theme.java <<'KEOF'
package dev.orimind.kinetic.gui;

public final class Theme {
    private Theme() {}

    public static final int BACKDROP = 0xEB121417;
    public static final int PANEL = 0xFF1A1E23;
    public static final int PANEL_BORDER = 0xFF143322;
    public static final int HEADER_FILL = 0xFF1B4D32;
    public static final int LIME = 0xFF84CC16;
    public static final int LIME_BRIGHT = 0xFFA3E635;
    public static final int TEXT = 0xFFE6EDE8;
    public static final int TEXT_DIM = 0xFF8A978F;
    public static final int TRACK = 0xFF0E1013;

    public static float easeOutBack(float t) {
        final float c1 = 1.70158f;
        final float c3 = c1 + 1f;
        final float p = t - 1f;
        return 1f + c3 * p * p * p + c1 * p * p;
    }

    public static float easeOutCubic(float t) {
        final float p = 1f - t;
        return 1f - p * p * p;
    }

    public static int withAlpha(int argb, float alpha) {
        int a = (int) (Math.max(0f, Math.min(1f, alpha)) * 255f);
        return (a << 24) | (argb & 0x00FFFFFF);
    }
}
KEOF

cat > $B/gui/KineticScreen.java <<'KEOF'
package dev.orimind.kinetic.gui;

import dev.orimind.kinetic.KineticFirstPersonClient;
import dev.orimind.kinetic.anim.AnimationRegistry;
import dev.orimind.kinetic.config.KineticConfig;
import net.minecraft.client.gui.DrawContext;
import net.minecraft.client.gui.screen.Screen;
import net.minecraft.text.Text;

/**
 * Lightweight touch-friendly config screen.
 * Open it with /kinetic on iPad or F8 with a keyboard.
 */
public final class KineticScreen extends Screen {

    private static final float OPEN_MS = 220f;

    private final Screen parent;
    private final KineticConfig cfg;
    private long openedAt;

    public KineticScreen(Screen parent) {
        super(Text.translatable("kinetic.gui.title"));
        this.parent = parent;
        this.cfg = KineticFirstPersonClient.config();
    }

    @Override
    protected void init() {
        openedAt = System.currentTimeMillis();
    }

    @Override
    public void render(DrawContext ctx, int mouseX, int mouseY, float deltaTicks) {
        float t = Math.min(1f, (System.currentTimeMillis() - openedAt) / OPEN_MS);
        float alpha = Theme.easeOutCubic(t);

        ctx.fill(0, 0, width, height, Theme.withAlpha(Theme.BACKDROP, alpha * 0.92f));

        int panelW = Math.min(520, width - 24);
        int panelH = Math.min(300, height - 24);
        int x = (width - panelW) / 2;
        int y = (height - panelH) / 2;

        ctx.fill(x - 1, y - 1, x + panelW + 1, y + panelH + 1, Theme.withAlpha(Theme.PANEL_BORDER, alpha));
        ctx.fill(x, y, x + panelW, y + panelH, Theme.withAlpha(Theme.PANEL, alpha));

        ctx.fill(x, y, x + panelW, y + 30, Theme.withAlpha(Theme.HEADER_FILL, alpha));
        ctx.drawText(textRenderer, Text.literal("Kinetic First Person"), x + 12, y + 11, Theme.withAlpha(Theme.TEXT, alpha), false);
        ctx.drawText(textRenderer, Text.literal("/kinetic"), x + panelW - 62, y + 11, Theme.withAlpha(Theme.LIME_BRIGHT, alpha), false);

        int cy = y + 48;
        ctx.drawText(textRenderer, Text.literal("Status"), x + 14, cy, Theme.withAlpha(Theme.LIME_BRIGHT, alpha), false);
        cy += 18;

        ctx.drawText(textRenderer, Text.literal("Physics: " + (cfg.enabled ? "enabled" : "disabled")), x + 14, cy, Theme.withAlpha(Theme.TEXT, alpha), false);
        cy += 14;
        ctx.drawText(textRenderer, Text.literal("Hand mass: " + round(cfg.handMass)), x + 14, cy, Theme.withAlpha(Theme.TEXT_DIM, alpha), false);
        cy += 14;
        ctx.drawText(textRenderer, Text.literal("Wrist stiffness: " + round(cfg.wristStiffness)), x + 14, cy, Theme.withAlpha(Theme.TEXT_DIM, alpha), false);
        cy += 14;
        ctx.drawText(textRenderer, Text.literal("Damping: " + round(cfg.dampingRatio)), x + 14, cy, Theme.withAlpha(Theme.TEXT_DIM, alpha), false);
        cy += 14;
        ctx.drawText(textRenderer, Text.literal("Loaded animations: " + AnimationRegistry.count()), x + 14, cy, Theme.withAlpha(Theme.TEXT_DIM, alpha), false);

        cy += 30;
        ctx.drawText(textRenderer, Text.literal("Controls"), x + 14, cy, Theme.withAlpha(Theme.LIME_BRIGHT, alpha), false);
        cy += 18;
        ctx.drawText(textRenderer, Text.literal("Move, sprint, crouch, jump, land, attack, mine, draw a bow, or hold heavy items."), x + 14, cy, Theme.withAlpha(Theme.TEXT, alpha), false);
        cy += 14;
        ctx.drawText(textRenderer, Text.literal("The first-person item uses spring physics and animation JSON files."), x + 14, cy, Theme.withAlpha(Theme.TEXT_DIM, alpha), false);
        cy += 14;
        ctx.drawText(textRenderer, Text.literal("Press Esc to close. On iPad, use the launcher keyboard/back button."), x + 14, cy, Theme.withAlpha(Theme.TEXT_DIM, alpha), false);

        cy += 30;
        ctx.fill(x + 14, cy, x + panelW - 14, cy + 2, Theme.withAlpha(Theme.PANEL_BORDER, alpha));
        cy += 12;
        ctx.drawText(textRenderer, Text.literal("Zink/iPad note: this mod does not call custom OpenGL or shaders."), x + 14, cy, Theme.withAlpha(Theme.LIME, alpha), false);
    }

    private static String round(float f) {
        return String.format("%.2f", f);
    }

    @Override
    public boolean shouldPause() {
        return false;
    }
}
KEOF

echo "setup5.sh done"
