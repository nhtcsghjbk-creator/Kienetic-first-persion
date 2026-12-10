#!/usr/bin/env bash
set -e

B=src/main/java/dev/orimind/kinetic
mkdir -p $B/anim $B/render $B/mixin

cat > $B/anim/ItemAnimationCategory.java <<'KEOF'
package dev.orimind.kinetic.anim;

import net.minecraft.item.BlockItem;
import net.minecraft.item.ItemStack;
import net.minecraft.registry.Registries;

public enum ItemAnimationCategory {
    SWORD("default_sword", 1.1f, 1.0f),
    AXE("default_sword", 1.8f, 0.8f),
    PICKAXE("default_pickaxe", 1.5f, 0.9f),
    SHOVEL("default_pickaxe", 1.3f, 0.9f),
    HOE("default_pickaxe", 1.2f, 0.95f),
    SHIELD("default_shield", 2.2f, 0.7f),
    BOW("default_bow", 1.0f, 1.0f),
    CROSSBOW("default_bow", 1.4f, 0.9f),
    TRIDENT("default_trident", 1.9f, 0.8f),
    FISHING("default_fishing", 0.7f, 1.2f),
    CONSUMABLE("default_consume", 0.6f, 1.3f),
    BLOCK("default_idle", 1.0f, 1.0f),
    GENERIC("default_idle", 1.0f, 1.0f);

    public final String defaultAnimation;
    public final float massMultiplier;
    public final float stiffnessMultiplier;

    ItemAnimationCategory(String defaultAnimation, float massMultiplier, float stiffnessMultiplier) {
        this.defaultAnimation = defaultAnimation;
        this.massMultiplier = massMultiplier;
        this.stiffnessMultiplier = stiffnessMultiplier;
    }

    public static ItemAnimationCategory classify(ItemStack stack) {
        if (stack == null || stack.isEmpty()) return GENERIC;
        String p = Registries.ITEM.getId(stack.getItem()).getPath();

        if (p.endsWith("sword")) return SWORD;
        if (p.endsWith("pickaxe")) return PICKAXE;
        if (p.endsWith("axe")) return AXE;
        if (p.endsWith("shovel")) return SHOVEL;
        if (p.endsWith("hoe")) return HOE;
        if (p.contains("shield")) return SHIELD;
        if (p.contains("crossbow")) return CROSSBOW;
        if (p.contains("bow")) return BOW;
        if (p.contains("trident") || p.contains("spear")) return TRIDENT;
        if (p.contains("fishing_rod")) return FISHING;
        if (p.contains("potion") || p.contains("bucket") || p.contains("bottle")
                || p.contains("apple") || p.contains("bread") || p.contains("stew")
                || p.contains("soup") || p.contains("berries") || p.contains("cooked")) {
            return CONSUMABLE;
        }
        if (stack.getItem() instanceof BlockItem) return BLOCK;
        return GENERIC;
    }
}
KEOF

cat > $B/anim/KeyframeAnimation.java <<'KEOF'
package dev.orimind.kinetic.anim;

public final class KeyframeAnimation {

    public static final int POS_X = 0;
    public static final int POS_Y = 1;
    public static final int POS_Z = 2;
    public static final int ROT_PITCH = 3;
    public static final int ROT_YAW = 4;
    public static final int ROT_ROLL = 5;
    public static final int CHANNELS = 6;

    public final String name;
    public final boolean loop;
    public final float duration;

    private final float[][] times = new float[CHANNELS][];
    private final float[][] values = new float[CHANNELS][];

    public KeyframeAnimation(String name, boolean loop, float duration) {
        this.name = name;
        this.loop = loop;
        this.duration = Math.max(0.0001f, duration);
    }

    public void setChannel(int channel, float[] t, float[] v) {
        times[channel] = t;
        values[channel] = v;
    }

    public float sample(int channel, float time) {
        final float[] t = times[channel];
        final float[] v = values[channel];
        if (t == null || t.length == 0) return 0f;
        if (t.length == 1) return v[0];

        float local = loop ? (time % duration) : Math.min(time, duration);
        if (local < t[0]) return v[0];
        if (local >= t[t.length - 1]) return v[v.length - 1];

        for (int i = 0; i < t.length - 1; i++) {
            float t0 = t[i];
            float t1 = t[i + 1];
            if (local >= t0 && local <= t1) {
                float span = t1 - t0;
                float a = span < 1.0e-6f ? 0f : (local - t0) / span;
                return v[i] + (v[i + 1] - v[i]) * a;
            }
        }
        return v[v.length - 1];
    }
}
KEOF

cat > $B/anim/AnimationRegistry.java <<'KEOF'
package dev.orimind.kinetic.anim;

import java.util.HashMap;
import java.util.Map;
import java.util.Set;

public final class AnimationRegistry {

    private static final Map<String, KeyframeAnimation> ANIMATIONS = new HashMap<>();
    public static final KeyframeAnimation BUILTIN_IDLE = buildIdle();

    private AnimationRegistry() {}

    public static void clear() { ANIMATIONS.clear(); }

    public static void register(KeyframeAnimation anim) { ANIMATIONS.put(anim.name, anim); }

    public static KeyframeAnimation getOrDefault(String name) {
        KeyframeAnimation a = ANIMATIONS.get(name);
        if (a != null) return a;
        a = ANIMATIONS.get("default_idle");
        return a != null ? a : BUILTIN_IDLE;
    }

    public static int count() { return ANIMATIONS.size(); }

    public static Set<String> names() { return ANIMATIONS.keySet(); }

    private static KeyframeAnimation buildIdle() {
        KeyframeAnimation idle = new KeyframeAnimation("default_idle", true, 2.4f);
        idle.setChannel(KeyframeAnimation.POS_Y,
                new float[]{0f, 1.2f, 2.4f}, new float[]{0f, -0.01f, 0f});
        idle.setChannel(KeyframeAnimation.ROT_ROLL,
                new float[]{0f, 1.2f, 2.4f}, new float[]{0f, 0.02f, 0f});
        return idle;
    }
}
KEOF

cat > $B/anim/AnimationLoader.java <<'KEOF'
package dev.orimind.kinetic.anim;

import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import net.fabricmc.fabric.api.resource.SimpleSynchronousResourceReloadListener;
import net.minecraft.resource.Resource;
import net.minecraft.resource.ResourceManager;
import net.minecraft.util.Identifier;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

public final class AnimationLoader implements SimpleSynchronousResourceReloadListener {

    private static final Logger LOGGER = LoggerFactory.getLogger("kineticfirstperson/anim");
    private static final Identifier ID = Identifier.of("kineticfirstperson", "animations");

    @Override
    public Identifier getFabricId() { return ID; }

    @Override
    public void reload(ResourceManager manager) {
        AnimationRegistry.clear();
        AnimationRegistry.register(AnimationRegistry.BUILTIN_IDLE);

        Map<Identifier, List<Resource>> found = manager.findAllResources(
                "kinetic_animations", path -> path.getPath().endsWith(".json"));

        for (Map.Entry<Identifier, List<Resource>> e : found.entrySet()) {
            List<Resource> stack = e.getValue();
            Resource top = stack.get(stack.size() - 1);
            try (InputStream in = top.getInputStream();
                 InputStreamReader reader = new InputStreamReader(in, StandardCharsets.UTF_8)) {
                JsonObject root = JsonParser.parseReader(reader).getAsJsonObject();
                AnimationRegistry.register(parse(stem(e.getKey()), root));
            } catch (Exception ex) {
                LOGGER.error("Failed to parse animation {}", e.getKey(), ex);
            }
        }
        LOGGER.info("Loaded {} kinetic animations", AnimationRegistry.count());
    }

    private static String stem(Identifier id) {
        String p = id.getPath();
        int slash = p.lastIndexOf('/');
        int dot = p.lastIndexOf('.');
        return p.substring(slash + 1, dot < 0 ? p.length() : dot);
    }

    private static KeyframeAnimation parse(String name, JsonObject root) {
        boolean loop = root.has("loop") && root.get("loop").getAsBoolean();
        float duration = root.has("duration") ? root.get("duration").getAsFloat() : 1.0f;

        KeyframeAnimation anim = new KeyframeAnimation(name, loop, duration);
        if (!root.has("channels")) return anim;

        JsonObject channels = root.getAsJsonObject("channels");
        put(anim, channels, "pos_x", KeyframeAnimation.POS_X);
        put(anim, channels, "pos_y", KeyframeAnimation.POS_Y);
        put(anim, channels, "pos_z", KeyframeAnimation.POS_Z);
        put(anim, channels, "rot_pitch", KeyframeAnimation.ROT_PITCH);
        put(anim, channels, "rot_yaw", KeyframeAnimation.ROT_YAW);
        put(anim, channels, "rot_roll", KeyframeAnimation.ROT_ROLL);
        return anim;
    }

    private static void put(KeyframeAnimation anim, JsonObject channels, String key, int idx) {
        if (!channels.has(key)) return;
        JsonArray keys = channels.getAsJsonArray(key);
        float[] t = new float[keys.size()];
        float[] v = new float[keys.size()];
        int i = 0;
        for (JsonElement el : keys) {
            JsonArray pair = el.getAsJsonArray();
            t[i] = pair.get(0).getAsFloat();
            v[i] = pair.get(1).getAsFloat();
            i++;
        }
        anim.setChannel(idx, t, v);
    }
}
KEOF

cat > $B/render/FirstPersonTransform.java <<'KEOF'
package dev.orimind.kinetic.render;

import dev.orimind.kinetic.anim.AnimationRegistry;
import dev.orimind.kinetic.anim.KeyframeAnimation;
import dev.orimind.kinetic.physics.PhysicsState;
import net.minecraft.client.util.math.MatrixStack;
import org.joml.Quaternionf;

public final class FirstPersonTransform {

    private final Quaternionf scratchQuat = new Quaternionf();

    private float animTime = 0f;
    private String activeAnim = "default_idle";

    public void setActiveAnimation(String name) {
        if (!name.equals(activeAnim)) {
            activeAnim = name;
            animTime = 0f;
        }
    }

    public void advance(float dt) { animTime += dt; }

    public String activeAnimation() { return activeAnim; }

    public void applyItem(MatrixStack matrices, PhysicsState s, float scale) {
        KeyframeAnimation anim = AnimationRegistry.getOrDefault(activeAnim);

        float px = s.itemX[0] + anim.sample(KeyframeAnimation.POS_X, animTime);
        float py = s.itemY[0] + anim.sample(KeyframeAnimation.POS_Y, animTime);
        float pz = s.itemZ[0] + anim.sample(KeyframeAnimation.POS_Z, animTime);

        float rp = s.itemPitch[0] + anim.sample(KeyframeAnimation.ROT_PITCH, animTime);
        float ry = s.itemYaw[0] + anim.sample(KeyframeAnimation.ROT_YAW, animTime);
        float rr = s.itemRoll[0] + anim.sample(KeyframeAnimation.ROT_ROLL, animTime);

        matrices.translate(px, py, pz);
        scratchQuat.rotationXYZ(rp, ry, rr);
        matrices.multiply(scratchQuat);
        if (Math.abs(scale - 1f) > 1.0e-5f) matrices.scale(scale, scale, scale);
    }

    public void applyArm(MatrixStack matrices, PhysicsState s) {
        matrices.translate(s.posX[0] * 0.8f, s.posY[0] * 0.8f, s.posZ[0] * 0.8f);
        scratchQuat.rotationXYZ(s.rotPitch[0] * 0.8f, s.rotYaw[0] * 0.8f, s.rotRoll[0] * 0.8f);
        matrices.multiply(scratchQuat);
    }
}
KEOF

cat > $B/mixin/HeldItemRendererMixin.java <<'KEOF'
package dev.orimind.kinetic.mixin;

import dev.orimind.kinetic.KineticFirstPersonClient;
import dev.orimind.kinetic.anim.ItemAnimationCategory;
import net.minecraft.client.network.AbstractClientPlayerEntity;
import net.minecraft.client.network.ClientPlayerEntity;
import net.minecraft.client.render.item.HeldItemRenderer;
import net.minecraft.client.util.math.MatrixStack;
import net.minecraft.item.ItemStack;
import net.minecraft.util.Hand;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

@Mixin(HeldItemRenderer.class)
public abstract class HeldItemRendererMixin {

    private boolean kinetic$pushedItem = false;

    @Inject(method = "renderItem", at = @At("HEAD"), require = 0)
    private void kinetic$tick(float tickProgress, MatrixStack matrices, Object queue,
                              ClientPlayerEntity player, int light, CallbackInfo ci) {
        if (!KineticFirstPersonClient.active() || player == null) return;
        ItemStack main = player.getMainHandStack();
        ItemAnimationCategory cat = ItemAnimationCategory.classify(main);
        KineticFirstPersonClient.engine().setHeldItem(main, cat);
        KineticFirstPersonClient.transform().setActiveAnimation(
                KineticFirstPersonClient.config().resolveAnimation(main, cat));
        KineticFirstPersonClient.engine().update(player, tickProgress);
        KineticFirstPersonClient.transform().advance(1f / 60f);
    }

    @Inject(method = "renderFirstPersonItem", at = @At("HEAD"), require = 0)
    private void kinetic$preItem(AbstractClientPlayerEntity player, float tickProgress, float pitch,
                                 Hand hand, float swingProgress, ItemStack item, float equipProgress,
                                 MatrixStack matrices, Object queue, int light, CallbackInfo ci) {
        kinetic$pushedItem = false;
        if (!KineticFirstPersonClient.active()) return;
        if (KineticFirstPersonClient.config().isBlacklisted(item)) return;
        matrices.push();
        KineticFirstPersonClient.transform().applyItem(matrices,
                KineticFirstPersonClient.engine().state, 1.0f);
        kinetic$pushedItem = true;
    }

    @Inject(method = "renderFirstPersonItem", at = @At("RETURN"), require = 0)
    private void kinetic$postItem(AbstractClientPlayerEntity player, float tickProgress, float pitch,
                                  Hand hand, float swingProgress, ItemStack item, float equipProgress,
                                  MatrixStack matrices, Object queue, int light, CallbackInfo ci) {
        if (kinetic$pushedItem) {
            matrices.pop();
            kinetic$pushedItem = false;
        }
    }
}
KEOF

cat > $B/mixin/GameRendererMixin.java <<'KEOF'
package dev.orimind.kinetic.mixin;

import dev.orimind.kinetic.KineticFirstPersonClient;
import net.minecraft.client.render.GameRenderer;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

@Mixin(GameRenderer.class)
public abstract class GameRendererMixin {

    @Inject(method = "render", at = @At("HEAD"), require = 0)
    private void kinetic$frameStart(CallbackInfo ci) {
        KineticFirstPersonClient.clearExternalOverride();
    }
}
KEOF

echo "setup4.sh done"
