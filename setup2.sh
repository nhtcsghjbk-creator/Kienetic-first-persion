#!/usr/bin/env bash
set -e

B=src/main/java/dev/orimind/kinetic
mkdir -p $B/gui/widget

cat > $B/gui/widget/KineticSlider.java <<'KINETIC_EOF'
package dev.orimind.kinetic.gui.widget;

import dev.orimind.kinetic.gui.Theme;
import net.minecraft.client.MinecraftClient;
import net.minecraft.client.gui.DrawContext;
import net.minecraft.text.Text;

import java.util.function.Consumer;
import java.util.function.Supplier;

/** Lime-accented slider with a live numeric pill and a reset button. */
public final class KineticSlider extends KineticWidget {

    private final Text label;
    private final float min, max;
    private final float defaultValue;
    private final Supplier<Float> getter;
    private final Consumer<Float> setter;

    private boolean dragging = false;
    private float knobAnim;

    public KineticSlider(int x, int y, int width, int height, Text label,
                         float min, float max, float defaultValue,
                         Supplier<Float> getter, Consumer<Float> setter) {
        super(x, y, width, height);
        this.label = label;
        this.min = min;
        this.max = max;
        this.defaultValue = defaultValue;
        this.getter = getter;
        this.setter = setter;
        this.knobAnim = norm(getter.get());
    }

    private float norm(float v) { return (v - min) / (max - min); }

    private float denorm(float t) { return min + (max - min) * Math.max(0f, Math.min(1f, t)); }

    private int trackRight() { return x + width - 56; }

    @Override
    public void render(DrawContext ctx, int mouseX, int mouseY, float dt) {
        MinecraftClient mc = MinecraftClient.getInstance();
        boolean over = isOver(mouseX, mouseY);
        hover = Theme.approach(hover, over ? 1f : 0f, 12f, dt);

        int trackY = y + height - 6;
        int trackH = 4;
        int trackRight = trackRight();
        int trackW = trackRight - x;

        ctx.drawText(mc.textRenderer, label, x, y, Theme.TEXT, false);
        ctx.fill(x, trackY, trackRight, trackY + trackH, Theme.TRACK);

        float target = norm(getter.get());
        knobAnim = Theme.approach(knobAnim, target, 16f, dt);
        int fillW = (int) (trackW * Math.max(0f, Math.min(1f, knobAnim)));
        int limeColor = Theme.lerpColor(Theme.LIME, Theme.LIME_BRIGHT, hover);
        ctx.fill(x, trackY, x + fillW, trackY + trackH, limeColor);

        int knobX = x + fillW;
        int knobR = 4;
        ctx.fill(knobX - knobR, trackY - knobR + 2, knobX + knobR, trackY + knobR + 2, limeColor);

        String txt = String.format("%.2f", getter.get());
        int pillX = trackRight + 6;
        ctx.fill(pillX, y + 2, x + width - 16, y + 14, Theme.HEADER_FILL);
        ctx.drawText(mc.textRenderer, Text.literal(txt), pillX + 4, y + 4, Theme.LIME_BRIGHT, false);

        int rx = x + width - 12;
        boolean overReset = mouseX >= rx && mouseX <= rx + 12 && mouseY >= y && mouseY <= y + 14;
        ctx.drawText(mc.textRenderer, Text.literal("R"), rx + 2, y + 4,
                overReset ? Theme.LIME_BRIGHT : Theme.TEXT_DIM, false);
    }

    @Override
    public boolean mouseClicked(double mx, double my, int button) {
        int rx = x + width - 12;
        if (mx >= rx && mx <= rx + 12 && my >= y && my <= y + 14) {
            setter.accept(defaultValue);
            return true;
        }
        int trackRight = trackRight();
        if (my >= y + height - 12 && my <= y + height + 2 && mx >= x - 4 && mx <= trackRight + 4) {
            dragging = true;
            apply(mx);
            return true;
        }
        return false;
    }

    @Override
    public boolean mouseDragged(double mx, double my, int button) {
        if (dragging) { apply(mx); return true; }
        return false;
    }

    @Override
    public void mouseReleased(double mx, double my, int button) { dragging = false; }

    private void apply(double mx) {
        float t = (float) ((mx - x) / (double) (trackRight() - x));
        setter.accept(denorm(t));
    }
}
KINETIC_EOF

cat > $B/gui/widget/KineticToggle.java <<'KINETIC_EOF'
package dev.orimind.kinetic.gui.widget;

import dev.orimind.kinetic.gui.Theme;
import net.minecraft.client.MinecraftClient;
import net.minecraft.client.gui.DrawContext;
import net.minecraft.text.Text;

import java.util.function.Consumer;
import java.util.function.Supplier;

/** Animated on/off switch with a lime knob when on. */
public final class KineticToggle extends KineticWidget {

    private final Text label;
    private final Supplier<Boolean> getter;
    private final Consumer<Boolean> setter;
    private float knob;

    public KineticToggle(int x, int y, int width, int height, Text label,
                         Supplier<Boolean> getter, Consumer<Boolean> setter) {
        super(x, y, width, height);
        this.label = label;
        this.getter = getter;
        this.setter = setter;
        this.knob = getter.get() ? 1f : 0f;
    }

    @Override
    public void render(DrawContext ctx, int mouseX, int mouseY, float dt) {
        MinecraftClient mc = MinecraftClient.getInstance();
        ctx.drawText(mc.textRenderer, label, x, y + 3, Theme.TEXT, false);

        int sw = 28, sh = 14;
        int sx = x + width - sw;
        int sy = y;
        boolean on = getter.get();
        knob = Theme.approach(knob, on ? 1f : 0f, 14f, dt);

        int base = Theme.lerpColor(Theme.TRACK, Theme.HEADER_FILL, knob);
        ctx.fill(sx, sy, sx + sw, sy + sh, base);
        int kx = sx + 2 + (int) ((sw - sh) * knob);
        int knobColor = Theme.lerpColor(Theme.TEXT_DIM, Theme.LIME_BRIGHT, knob);
        ctx.fill(kx, sy + 2, kx + sh - 4, sy + sh - 2, knobColor);
    }

    @Override
    public boolean mouseClicked(double mx, double my, int button) {
        if (isOver(mx, my)) { setter.accept(!getter.get()); return true; }
        return false;
    }
}
KINETIC_EOF

cat > $B/gui/widget/KineticTab.java <<'KINETIC_EOF'
package dev.orimind.kinetic.gui.widget;

import dev.orimind.kinetic.gui.Theme;
import net.minecraft.client.MinecraftClient;
import net.minecraft.client.gui.DrawContext;
import net.minecraft.text.Text;

import java.util.function.Consumer;

/** Sidebar tab with staggered slide-in and a lime active indicator bar. */
public final class KineticTab extends KineticWidget {

    private final Text label;
    private final int index;
    private final Consumer<Integer> onSelect;
    public float slideIn = 0f;
    private float activeAnim = 0f;

    public KineticTab(int x, int y, int width, int height, Text label, int index, Consumer<Integer> onSelect) {
        super(x, y, width, height);
        this.label = label;
        this.index = index;
        this.onSelect = onSelect;
    }

    public void render(DrawContext ctx, int mouseX, int mouseY, float dt, boolean active) {
        MinecraftClient mc = MinecraftClient.getInstance();
        boolean over = isOver(mouseX, mouseY);
        hover = Theme.approach(hover, over ? 1f : 0f, 12f, dt);
        activeAnim = Theme.approach(activeAnim, active ? 1f : 0f, 14f, dt);

        int offset = (int) ((1f - slideIn) * 12f);
        int ry = y + offset;
        float alpha = slideIn;

        int fill = Theme.lerpColor(Theme.PANEL, Theme.ACTIVE_FILL, activeAnim);
        fill = Theme.lerpColor(fill, Theme.HEADER_FILL, hover * 0.4f);
        ctx.fill(x, ry, x + width, ry + height, Theme.withAlpha(fill, alpha));

        if (activeAnim > 0.01f) {
            int barH = (int) (height * activeAnim);
            int by = ry + (height - barH) / 2;
            ctx.fill(x, by, x + 3, by + barH, Theme.withAlpha(Theme.LIME_BRIGHT, alpha));
        }

        int textColor = Theme.lerpColor(Theme.TEXT_DIM, Theme.TEXT, activeAnim);
        ctx.drawText(mc.textRenderer, label, x + 10, ry + (height - 9) / 2,
                Theme.withAlpha(textColor, alpha), false);
    }

    @Override
    public void render(DrawContext ctx, int mouseX, int mouseY, float dt) {
        render(ctx, mouseX, mouseY, dt, false);
    }

    @Override
    public boolean mouseClicked(double mx, double my, int button) {
        if (isOver(mx, my)) { onSelect.accept(index); return true; }
        return false;
    }
}
KINETIC_EOF

cat > $B/gui/KineticScreen.java <<'KINETIC_EOF'
package dev.orimind.kinetic.gui;

import dev.orimind.kinetic.KineticFirstPersonClient;
import dev.orimind.kinetic.anim.AnimationRegistry;
import dev.orimind.kinetic.anim.ItemAnimationCategory;
import dev.orimind.kinetic.anim.KeyframeAnimation;
import dev.orimind.kinetic.config.KineticConfig;
import dev.orimind.kinetic.gui.widget.KineticSlider;
import dev.orimind.kinetic.gui.widget.KineticTab;
import dev.orimind.kinetic.gui.widget.KineticToggle;
import dev.orimind.kinetic.gui.widget.KineticWidget;
import net.minecraft.client.MinecraftClient;
import net.minecraft.client.gui.Click;
import net.minecraft.client.gui.DrawContext;
import net.minecraft.client.gui.screen.Screen;
import net.minecraft.client.input.CharInput;
import net.minecraft.client.input.KeyInput;
import net.minecraft.item.ItemStack;
import net.minecraft.item.Items;
import net.minecraft.registry.Registries;
import net.minecraft.text.Text;
import net.minecraft.util.Identifier;
import org.joml.Matrix3x2fStack;
import org.lwjgl.glfw.GLFW;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.List;
import java.util.function.Consumer;
import java.util.function.Supplier;

/**
 * Charcoal / Dark-Green / Lime animated settings screen.
 * Open: 220 ms overshoot scale 0.88 -> 1.02 -> 1.0, alpha fade, staggered tab slide-in.
 * Close: reverse fade and scale, then return to the parent screen.
 */
public final class KineticScreen extends Screen {

    private static final float OPEN_MS = 220f;
    private static final float CLOSE_MS = 160f;
    private static final int VIEW = 184;

    private final Screen parent;
    private final KineticConfig cfg;

    private long openedAt;
    private boolean closing = false;
    private long closeStartedAt;
    private long lastFrameNanos = 0L;

    private int panelX, panelY, panelW, panelH;
    private final int sidebarW = 130;

    private int activeTab = 0;
    private final List<KineticTab> tabs = new ArrayList<>();
    private final List<KineticWidget> physicsWidgets = new ArrayList<>();
    private final List<KineticWidget> previewWidgets = new ArrayList<>();
    private final List<KineticWidget> mixerWidgets = new ArrayList<>();
    private final List<KineticWidget> profileWidgets = new ArrayList<>();

    private final String[] previewActions = {"Idle", "Walk", "Sprint", "Attack", "Use"};
    private int previewAction = 0;
    private float previewTime = 0f;
    private float previewPosX = 0f, previewPosY = 0f, previewPosZ = 0f;
    private float previewPitch = 0f, previewYaw = 0f, previewRoll = 0f;
    private final ItemStack[] previewItems = {
            new ItemStack(Items.DIAMOND_SWORD), new ItemStack(Items.IRON_AXE),
            new ItemStack(Items.NETHERITE_PICKAXE), new ItemStack(Items.BOW),
            new ItemStack(Items.SHIELD), new ItemStack(Items.TRIDENT),
            new ItemStack(Items.FISHING_ROD), new ItemStack(Items.APPLE)
    };
    private int previewItemIndex = 0;

    private String searchQuery = "";
    private boolean searchFocused = false;
    private int mixerScroll = 0;
    private final List<Identifier> mixerMatches = new ArrayList<>();
    private String cachedQuery = null;

    private String profileName = "my_profile";
    private boolean profileFocused = false;
    private String statusLine = "";

    public KineticScreen(Screen parent) {
        super(Text.translatable("kinetic.gui.title"));
        this.parent = parent;
        this.cfg = KineticFirstPersonClient.config();
    }

    @Override
    protected void init() {
        openedAt = System.currentTimeMillis();
        closing = false;

        panelW = Math.min(620, width - 20);
        panelH = Math.min(360, height - 20);
        panelX = (width - panelW) / 2;
        panelY = (height - panelH) / 2;

        tabs.clear();
        String[] tabKeys = {"kinetic.tab.physics", "kinetic.tab.preview", "kinetic.tab.mixer", "kinetic.tab.profiles"};
        for (int i = 0; i < tabKeys.length; i++) {
            tabs.add(new KineticTab(panelX + 8, panelY + 36 + i * 30, sidebarW - 16, 24,
                    Text.translatable(tabKeys[i]), i, this::selectTab));
        }

        buildPhysicsTab();
        buildPreviewTab();
        mixerWidgets.clear();
        buildProfilesTab();
    }

    private int contentX() { return panelX + sidebarW + 12; }
    private int contentY() { return panelY + 36; }
    private int contentW() { return panelW - sidebarW - 24; }

    private KineticSlider slider(int x, int y, int w, Text label, float min, float max, float def,
                                 Supplier<Float> g, Consumer<Float> s) {
        return new KineticSlider(x, y, w, 20, label, min, max, def, g, s);
    }

    private void buildPhysicsTab() {
        physicsWidgets.clear();
        int x = contentX(), y = contentY(), w = contentW();
        int row = 0;
        physicsWidgets.add(new KineticToggle(x, y + row++ * 30, w, 16, Text.translatable("kinetic.toggle.enabled"),
                () -> cfg.enabled, v -> cfg.enabled = v));
        physicsWidgets.add(slider(x, y + row++ * 30, w, Text.translatable("kinetic.slider.hand_mass"), 0.2f, 4.0f, 1.0f,
                () -> cfg.handMass, v -> cfg.handMass = v));
        physicsWidgets.add(slider(x, y + row++ * 30, w, Text.translatable("kinetic.slider.wrist_stiffness"), 20f, 400f, 120f,
                () -> cfg.wristStiffness, v -> cfg.wristStiffness = v));
        physicsWidgets.add(slider(x, y + row++ * 30, w, Text.translatable("kinetic.slider.damping"), 0.1f, 2.0f, 0.65f,
                () -> cfg.dampingRatio, v -> cfg.dampingRatio = v));
        physicsWidgets.add(slider(x, y + row++ * 30, w, Text.translatable("kinetic.slider.torque"), 0f, 3f, 1f,
                () -> cfg.mouseTorque, v -> cfg.mouseTorque = v));
        physicsWidgets.add(slider(x, y + row++ * 30, w, Text.translatable("kinetic.slider.landing"), 0f, 3f, 1f,
                () -> cfg.landingImpact, v -> cfg.landingImpact = v));
        physicsWidgets.add(slider(x, y + row * 30, w, Text.translatable("kinetic.slider.bobbing"), 0f, 3f, 1f,
                () -> cfg.bobbingScale, v -> cfg.bobbingScale = v));
    }

    private void buildPreviewTab() {
        previewWidgets.clear();
        int x = contentX() + VIEW + 16, y = contentY(), w = Math.max(80, contentW() - VIEW - 16);
        int row = 0;
        previewWidgets.add(slider(x, y + row++ * 26, w, Text.literal("Pos X"), -0.5f, 0.5f, 0f, () -> previewPosX, v -> previewPosX = v));
        previewWidgets.add(slider(x, y + row++ * 26, w, Text.literal("Pos Y"), -0.5f, 0.5f, 0f, () -> previewPosY, v -> previewPosY = v));
        previewWidgets.add(slider(x, y + row++ * 26, w, Text.literal("Pos Z"), -0.5f, 0.5f, 0f, () -> previewPosZ, v -> previewPosZ = v));
        previewWidgets.add(slider(x, y + row++ * 26, w, Text.literal("Pitch"), -3.14f, 3.14f, 0f, () -> previewPitch, v -> previewPitch = v));
        previewWidgets.add(slider(x, y + row++ * 26, w, Text.literal("Yaw"), -3.14f, 3.14f, 0f, () -> previewYaw, v -> previewYaw = v));
        previewWidgets.add(slider(x, y + row++ * 26, w, Text.literal("Roll"), -3.14f, 3.14f, 0f, () -> previewRoll, v -> previewRoll = v));
        previewWidgets.add(slider(x, y + row * 26, w, Text.literal("Scale"), 0.5f, 1.5f, 1f, () -> cfg.previewScale, v -> cfg.previewScale = v));
    }

    private void buildProfilesTab() {
        profileWidgets.clear();
        profileWidgets.add(slider(contentX(), contentY() + 60, contentW(), Text.literal("Item Scale"), 0.5f, 1.5f, 1f,
                () -> cfg.previewScale, v -> cfg.previewScale = v));
    }

    private void selectTab(int i) { activeTab = i; statusLine = ""; }

    private List<KineticWidget> activeWidgets() {
        switch (activeTab) {
            case 0: return physicsWidgets;
            case 1: return previewWidgets;
            case 2: return mixerWidgets;
            default: return profileWidgets;
        }
    }

    // ------------------------------------------------------------------ render

    @Override
    public void render(DrawContext ctx, int mouseX, int mouseY, float deltaTicks) {
        long now = System.nanoTime();
        float dt = lastFrameNanos == 0L ? 1f / 60f : (now - lastFrameNanos) / 1.0e9f;
        lastFrameNanos = now;
        if (dt > 0.05f) dt = 0.05f;

        float t;
        if (closing) {
            t = 1f - Math.min(1f, (System.currentTimeMillis() - closeStartedAt) / CLOSE_MS);
            if (t <= 0f) { finishClose(); return; }
        } else {
            t = Math.min(1f, (System.currentTimeMillis() - openedAt) / OPEN_MS);
        }
        float alpha = Theme.easeOutCubic(t);
        float scale = closing ? 0.88f + 0.12f * Theme.easeOutCubic(t)
                              : 0.88f + 0.12f * Theme.easeOutBack(t);

        ctx.fill(0, 0, width, height, Theme.withAlpha(Theme.BACKDROP, alpha * 0.92f));

        Matrix3x2fStack m = ctx.getMatrices();
        m.pushMatrix();
        float cx = panelX + panelW / 2f, cy = panelY + panelH / 2f;
        m.translate(cx, cy);
        m.scale(scale, scale);
        m.translate(-cx, -cy);

        ctx.fill(panelX - 1, panelY - 1, panelX + panelW + 1, panelY + panelH + 1, Theme.withAlpha(Theme.PANEL_BORDER, alpha));
        ctx.fill(panelX, panelY, panelX + panelW, panelY + panelH, Theme.withAlpha(Theme.PANEL, alpha));

        ctx.fill(panelX, panelY, panelX + panelW, panelY + 26, Theme.withAlpha(Theme.HEADER_FILL, alpha));
        ctx.drawText(textRenderer, title, panelX + 10, panelY + 9, Theme.withAlpha(Theme.TEXT, alpha), false);
        ctx.drawText(textRenderer, Text.literal("F8 / /kinetic"), panelX + panelW - 80, panelY + 9,
                Theme.withAlpha(Theme.LIME_BRIGHT, alpha), false);

        ctx.fill(panelX, panelY + 26, panelX + sidebarW, panelY + panelH, Theme.withAlpha(0xFF15181C, alpha));
        for (int i = 0; i < tabs.size(); i++) {
            KineticTab tab = tabs.get(i);
            float stagger = Math.max(0f, Math.min(1f, (t * OPEN_MS - i * 40f) / 160f));
            tab.slideIn = closing ? alpha : Theme.easeOutCubic(stagger);
            tab.render(ctx, mouseX, mouseY, dt, i == activeTab);
        }

        int cardX = contentX() - 6, cardY = contentY() - 6;
        ctx.fill(cardX - 1, cardY - 1, panelX + panelW - 5, panelY + panelH - 5, Theme.withAlpha(Theme.PANEL_BORDER, alpha));
        ctx.fill(cardX, cardY, panelX + panelW - 6, panelY + panelH - 6, Theme.withAlpha(0xFF171B20, alpha));

        if (activeTab == 1) renderPreview(ctx, mouseX, mouseY, dt, alpha);
        else if (activeTab == 2) renderMixer(ctx, mouseX, mouseY, alpha);
        else if (activeTab == 3) renderProfiles(ctx, mouseX, mouseY, alpha);

        for (KineticWidget w : activeWidgets()) w.render(ctx, mouseX, mouseY, dt);

        if (!statusLine.isEmpty()) {
            ctx.drawText(textRenderer, Text.literal(statusLine), contentX(), panelY + panelH - 18,
                    Theme.withAlpha(Theme.LIME, alpha), false);
        }

        m.popMatrix();
    }

    private void renderPreview(DrawContext ctx, int mouseX, int mouseY, float dt, float alpha) {
        int vx = contentX(), vy = contentY();
        ctx.fill(vx - 2, vy - 2, vx + VIEW + 2, vy + VIEW + 2, Theme.withAlpha(Theme.HEADER_FILL, alpha));
        ctx.fill(vx, vy, vx + VIEW, vy + VIEW, Theme.withAlpha(0xFF0B0D10, alpha));

        previewTime += dt;
        KeyframeAnimation anim = AnimationRegistry.getOrDefault(previewAnimationName());
        float ax = anim.sample(KeyframeAnimation.POS_X, previewTime);
        float ay = anim.sample(KeyframeAnimation.POS_Y, previewTime);
        float az = anim.sample(KeyframeAnimation.POS_Z, previewTime);
        float ap = anim.sample(KeyframeAnimation.ROT_PITCH, previewTime);
        float ayaw = anim.sample(KeyframeAnimation.ROT_YAW, previewTime);
        float ar = anim.sample(KeyframeAnimation.ROT_ROLL, previewTime);

        // Walk / sprint: add a figure-eight bob on top of the item's own loop.
        if (previewAction == 1 || previewAction == 2) {
            float speed = previewAction == 2 ? 14f : 9f;
            float amp = previewAction == 2 ? 1.6f : 1f;
            ax += (float) Math.sin(previewTime * speed) * 0.03f * amp;
            ay += Math.abs((float) Math.sin(previewTime * speed * 2f)) * -0.035f * amp;
            ar += (float) Math.sin(previewTime * speed) * 0.08f * amp;
        }

        Matrix3x2fStack m = ctx.getMatrices();
        m.pushMatrix();
        float px = vx + VIEW / 2f + (previewPosX + ax) * 160f;
        float py = vy + VIEW / 2f - (previewPosY + ay) * 160f;
        float sc = cfg.previewScale * 6.0f * (1f + (previewPosZ + az) * 0.5f);
        m.translate(px, py);
        m.rotate(previewRoll + ar + (previewPitch + ap) * 0.35f + (previewYaw + ayaw) * 0.2f);
        m.scale(sc, sc);
        m.translate(-8f, -8f);
        ctx.drawItem(previewItems[previewItemIndex], 0, 0);
        m.popMatrix();

        int by = vy + VIEW + 8;
        for (int i = 0; i < previewActions.length; i++) {
            int x0 = vx + i * 37;
            boolean active = i == previewAction;
            boolean over = mouseX >= x0 && mouseX <= x0 + 34 && mouseY >= by && mouseY <= by + 14;
            int fill = active ? Theme.ACTIVE_FILL : (over ? Theme.PANEL_BORDER : Theme.TRACK);
            ctx.fill(x0, by, x0 + 34, by + 14, Theme.withAlpha(fill, alpha));
            if (active) ctx.fill(x0, by + 12, x0 + 34, by + 14, Theme.withAlpha(Theme.LIME_BRIGHT, alpha));
            ctx.drawText(textRenderer, Text.literal(previewActions[i]), x0 + 3, by + 3,
                    Theme.withAlpha(active ? Theme.TEXT : Theme.TEXT_DIM, alpha), false);
        }
        String itemName = Registries.ITEM.getId(previewItems[previewItemIndex].getItem()).getPath();
        ctx.drawText(textRenderer, Text.literal("< " + itemName + " >  (tap to change)"), vx, by + 20,
                Theme.withAlpha(Theme.LIME, alpha), false);
        ctx.drawText(textRenderer, Text.literal("anim: " + anim.name), vx, by + 32,
                Theme.withAlpha(Theme.TEXT_DIM, alpha), false);
    }

    private String previewAnimationName() {
        ItemStack stack = previewItems[previewItemIndex];
        ItemAnimationCategory cat = ItemAnimationCategory.classify(stack);
        if (previewAction == 3) {
            return (cat == ItemAnimationCategory.PICKAXE || cat == ItemAnimationCategory.SHOVEL
                    || cat == ItemAnimationCategory.HOE) ? "default_pickaxe" : "default_sword";
        }
        if (previewAction == 4) {
            if (cat == ItemAnimationCategory.SHIELD) return "default_shield";
            if (cat == ItemAnimationCategory.CONSUMABLE) return "default_consume";
            if (cat == ItemAnimationCategory.TRIDENT) return "default_trident";
            if (cat == ItemAnimationCategory.FISHING) return "default_fishing";
            return "default_bow";
        }
        if (previewAction == 0 || previewAction == 1 || previewAction == 2) return "default_idle";
        return cfg.resolveAnimation(stack, cat);
    }

    private List<Identifier> matchingItems() {
        if (!searchQuery.equals(cachedQuery)) {
            cachedQuery = searchQuery;
            mixerMatches.clear();
            String q = searchQuery.toLowerCase();
            for (Identifier id : Registries.ITEM.getIds()) {
                if (q.isEmpty() || id.toString().contains(q)) mixerMatches.add(id);
            }
            mixerMatches.sort(Comparator.comparing(Identifier::toString));
        }
        return mixerMatches;
    }

    private int mixerRows() { return Math.max(1, (panelH - 90) / 16); }

    private void renderMixer(DrawContext ctx, int mouseX, int mouseY, float alpha) {
        int x = contentX(), y = contentY(), w = contentW();
        ctx.fill(x, y, x + w, y + 16, Theme.withAlpha(searchFocused ? Theme.HEADER_FILL : Theme.TRACK, alpha));
        String shown = searchQuery.isEmpty() && !searchFocused ? "Tap to search items..." : searchQuery + (searchFocused ? "_" : "");
        ctx.drawText(textRenderer, Text.literal(shown), x + 4, y + 4,
                Theme.withAlpha(searchQuery.isEmpty() ? Theme.TEXT_DIM : Theme.TEXT, alpha), false);

        List<Identifier> matches = matchingItems();
        int maxRows = mixerRows();
        mixerScroll = Math.max(0, Math.min(mixerScroll, Math.max(0, matches.size() - maxRows)));

        for (int i = 0; i < maxRows && mixerScroll + i < matches.size(); i++) {
            String idStr = matches.get(mixerScroll + i).toString();
            int ry = y + 22 + i * 16;
            boolean over = mouseX >= x && mouseX <= x + w && mouseY >= ry && mouseY <= ry + 16;
            if (over) ctx.fill(x, ry, x + w, ry + 16, Theme.withAlpha(Theme.PANEL_BORDER, alpha * 0.6f));
            String anim = cfg.itemOverrides.getOrDefault(idStr, "(auto)");
            boolean bl = cfg.blacklist.contains(idStr);
            ctx.drawText(textRenderer, Text.literal(trim(idStr, 26)), x + 2, ry + 4,
                    Theme.withAlpha(bl ? Theme.TEXT_DIM : Theme.TEXT, alpha), false);
            ctx.drawText(textRenderer, Text.literal(trim(anim, 16)), x + w - 150, ry + 4,
                    Theme.withAlpha(Theme.LIME, alpha), false);
            ctx.fill(x + w - 46, ry + 2, x + w - 2, ry + 14, Theme.withAlpha(bl ? Theme.ACTIVE_FILL : Theme.TRACK, alpha));
            ctx.drawText(textRenderer, Text.literal(bl ? "BLOCK" : "allow"), x + w - 42, ry + 4,
                    Theme.withAlpha(bl ? Theme.LIME_BRIGHT : Theme.TEXT_DIM, alpha), false);
        }
        ctx.drawText(textRenderer, Text.literal(matches.size() + " items | tap anim to cycle, tap pill to block"),
                x, panelY + panelH - 30, Theme.withAlpha(Theme.TEXT_DIM, alpha), false);
    }

    private void renderProfiles(DrawContext ctx, int mouseX, int mouseY, float alpha) {
        int x = contentX(), y = contentY(), w = contentW();
        ctx.drawText(textRenderer, Text.literal("Profile name"), x, y, Theme.withAlpha(Theme.TEXT, alpha), false);
        ctx.fill(x, y + 12, x + w / 2, y + 28, Theme.withAlpha(profileFocused ? Theme.HEADER_FILL : Theme.TRACK, alpha));
        ctx.drawText(textRenderer, Text.literal(profileName + (profileFocused ? "_" : "")), x + 4, y + 16,
                Theme.withAlpha(Theme.TEXT, alpha), false);

        String[] labels = {"Save", "Export JSON", "Reset", "Reload Anims"};
        for (int i = 0; i < labels.length; i++) {
            int bx = x + w / 2 + 8 + (i % 2) * 90;
            int by = y + 12 + (i / 2) * 20;
            boolean over = mouseX >= bx && mouseX <= bx + 84 && mouseY >= by && mouseY <= by + 16;
            ctx.fill(bx, by, bx + 84, by + 16, Theme.withAlpha(over ? Theme.ACTIVE_FILL : Theme.PANEL_BORDER, alpha));
            ctx.drawText(textRenderer, Text.literal(labels[i]), bx + 4, by + 4,
                    Theme.withAlpha(over ? Theme.LIME_BRIGHT : Theme.TEXT, alpha), false);
        }
        ctx.drawText(textRenderer, Text.literal("Blacklist: " + cfg.blacklist.size()
                        + "   Overrides: " + cfg.itemOverrides.size()
                        + "   Animations: " + AnimationRegistry.count()),
                x, y + 100, Theme.withAlpha(Theme.TEXT_DIM, alpha), false);
    }

    private static String trim(String s, int n) {
        return s.length() <= n ? s : s.substring(0, n - 1) + "~";
    }

    // ------------------------------------------------------------------ input

    @Override
    public boolean mouseClicked(Click click, boolean doubled) {
        double mx = click.x(), my = click.y();
        int button = click.button();
        if (closing) return true;

        for (KineticTab tab : tabs) if (tab.mouseClicked(mx, my, button)) return true;
        for (KineticWidget w : activeWidgets()) if (w.mouseClicked(mx, my, button)) return true;

        if (activeTab == 1) {
            int vx = contentX(), by = contentY() + VIEW + 8;
            for (int i = 0; i < previewActions.length; i++) {
                int x0 = vx + i * 37;
                if (mx >= x0 && mx <= x0 + 34 && my >= by && my <= by + 14) {
                    previewAction = i;
                    previewTime = 0f;
                    return true;
                }
            }
            if (my >= by + 18 && my <= by + 30 && mx >= vx && mx <= vx + VIEW) {
                int step = button == 1 ? previewItems.length - 1 : 1;
                previewItemIndex = (previewItemIndex + step) % previewItems.length;
                previewTime = 0f;
                return true;
            }
        } else if (activeTab == 2) {
            int x = contentX(), y = contentY(), w = contentW();
            searchFocused = mx >= x && mx <= x + w && my >= y && my <= y + 16;
            if (searchFocused) return true;
            List<Identifier> matches = matchingItems();
            int maxRows = mixerRows();
            for (int i = 0; i < maxRows && mixerScroll + i < matches.size(); i++) {
                int ry = y + 22 + i * 16;
                if (my < ry || my > ry + 16) continue;
                String idStr = matches.get(mixerScroll + i).toString();
                if (mx >= x + w - 46 && mx <= x + w - 2) {
                    if (!cfg.blacklist.remove(idStr)) cfg.blacklist.add(idStr);
                    return true;
                }
                if (mx >= x + w - 150 && mx < x + w - 46) {
                    cycleOverride(idStr);
                    return true;
                }
            }
        } else if (activeTab == 3) {
            int x = contentX(), y = contentY(), w = contentW();
            profileFocused = mx >= x && mx <= x + w / 2 && my >= y + 12 && my <= y + 28;
            if (profileFocused) return true;
            for (int i = 0; i < 4; i++) {
                int bx = x + w / 2 + 8 + (i % 2) * 90;
                int by = y + 12 + (i / 2) * 20;
                if (mx >= bx && mx <= bx + 84 && my >= by && my <= by + 16) {
                    if (i == 0) {
                        KineticFirstPersonClient.configManager().save();
                        statusLine = "Saved config.";
                    } else if (i == 1) {
                        statusLine = "Exported: " + KineticFirstPersonClient.configManager().exportProfile(profileName).getFileName();
                    } else if (i == 2) {
                        cfg.resetTunables();
                        KineticFirstPersonClient.engine().resetState();
                        statusLine = "Tunables reset.";
                    } else {
                        MinecraftClient.getInstance().reloadResources();
                        statusLine = "Reloading resources...";
                    }
                    return true;
                }
            }
        }
        return super.mouseClicked(click, doubled);
    }

    private void cycleOverride(String idStr) {
        String[] names = AnimationRegistry.names().toArray(new String[0]);
        Arrays.sort(names);
        if (names.length == 0) return;
        String cur = cfg.itemOverrides.get(idStr);
        if (cur == null) { cfg.itemOverrides.put(idStr, names[0]); return; }
        int idx = Arrays.asList(names).indexOf(cur);
        if (idx < 0 || idx + 1 >= names.length) cfg.itemOverrides.remove(idStr);
        else cfg.itemOverrides.put(idStr, names[idx + 1]);
    }

    @Override
    public boolean mouseDragged(Click click, double offsetX, double offsetY) {
        for (KineticWidget w : activeWidgets()) {
            if (w.mouseDragged(click.x(), click.y(), click.button())) return true;
        }
        return super.mouseDragged(click, offsetX, offsetY);
    }

    @Override
    public boolean mouseReleased(Click click) {
        for (KineticWidget w : activeWidgets()) w.mouseReleased(click.x(), click.y(), click.button());
        return super.mouseReleased(click);
    }

    @Override
    public boolean mouseScrolled(double mouseX, double mouseY, double horizontalAmount, double verticalAmount) {
        if (activeTab == 2) {
            mixerScroll -= (int) Math.signum(verticalAmount) * 3;
            if (mixerScroll < 0) mixerScroll = 0;
            return true;
        }
        return super.mouseScrolled(mouseX, mouseY, horizontalAmount, verticalAmount);
    }

    @Override
    public boolean keyPressed(KeyInput input) {
        int key = input.key();
        if (key == GLFW.GLFW_KEY_ESCAPE || (key == GLFW.GLFW_KEY_F8 && !searchFocused && !profileFocused)) {
            close();
            return true;
        }
        if (searchFocused || profileFocused) {
            if (key == GLFW.GLFW_KEY_BACKSPACE) {
                if (searchFocused && !searchQuery.isEmpty()) {
                    searchQuery = searchQuery.substring(0, searchQuery.length() - 1);
                    mixerScroll = 0;
                }
                if (profileFocused && !profileName.isEmpty()) {
                    profileName = profileName.substring(0, profileName.length() - 1);
                }
                return true;
            }
            if (key == GLFW.GLFW_KEY_ENTER) {
                searchFocused = false;
                profileFocused = false;
                return true;
            }
        }
        return super.keyPressed(input);
    }

    @Override
    public boolean charTyped(CharInput input) {
        int cp = input.codepoint();
        if (cp < 32) return false;
        String ch = new String(Character.toChars(cp));
        if (searchFocused) { searchQuery += ch; mixerScroll = 0; return true; }
        if (profileFocused) { profileName += ch; return true; }
        return super.charTyped(input);
    }

    // ------------------------------------------------------------------ lifecycle

    @Override
    public boolean shouldCloseOnEsc() { return false; }

    @Override
    public boolean shouldPause() { return false; }

    @Override
    public void close() {
        if (!closing) {
            closing = true;
            closeStartedAt = System.currentTimeMillis();
        }
    }

    private void finishClose() {
        KineticFirstPersonClient.configManager().save();
        KineticFirstPersonClient.engine().resetState();
        if (client != null) client.setScreen(parent);
    }

    @Override
    public void renderBackground(DrawContext context, int mouseX, int mouseY, float deltaTicks) {
        // Custom animated charcoal backdrop is drawn in render().
    }
}
KINETIC_EOF

cat > $B/gui/ModMenuIntegration.java <<'KINETIC_EOF'
package dev.orimind.kinetic.gui;

import com.terraformersmc.modmenu.api.ConfigScreenFactory;
import com.terraformersmc.modmenu.api.ModMenuApi;

/** Adds the Configure button in Mod Menu. */
public final class ModMenuIntegration implements ModMenuApi {
    @Override
    public ConfigScreenFactory<?> getModConfigScreenFactory() {
        return KineticScreen::new;
    }
}
KINETIC_EOF

echo "setup2.sh finished: all mod files written."
