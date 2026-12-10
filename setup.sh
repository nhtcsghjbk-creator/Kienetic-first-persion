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
