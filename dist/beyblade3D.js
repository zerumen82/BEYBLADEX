"use strict";
// Realistic Beyblade 3D Visualization with Three.js
// Features: Multiple camera angles, realistic materials, shadows, part customization
// @ts-nocheck
// Import Three.js
const THREE = require('three');
// =====================
// SCENE SETUP
// =====================
const scene = new THREE.Scene();
scene.background = new THREE.Color(0x0a0a1f);
scene.fog = new THREE.Fog(0x0a0a1f, 10, 50);
// =====================
// CAMERA SETUP
// =====================
const camera = new THREE.PerspectiveCamera(60, window.innerWidth / window.innerHeight, 0.1, 1000);
// Multiple camera positions for different views
const cameraPositions = {
    top: new THREE.Vector3(0, 15, 0),
    side: new THREE.Vector3(15, 8, 0),
    front: new THREE.Vector3(0, 8, 15),
    isometric: new THREE.Vector3(10, 10, 10)
};
camera.position.copy(cameraPositions.top);
camera.lookAt(0, 0, 0);
// =====================
// RENDERER WITH SHADOWS
// =====================
const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true });
renderer.setSize(window.innerWidth, window.innerHeight);
renderer.setPixelRatio(window.devicePixelRatio);
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.outputColorSpace = THREE.SRGBColorSpace;
document.body.appendChild(renderer.domElement);
// =====================
// ORBIT CONTROLS
// =====================
const controls = new THREE.OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;
controls.dampingFactor = 0.05;
controls.maxPolarAngle = Math.PI / 2.1; // Prevent flipping upside down
controls.minDistance = 5;
controls.maxDistance = 30;
// =====================
// LIGHTING - Cinematic setup
// =====================
// Ambient light
const ambientLight = new THREE.AmbientLight(0x444466, 0.6);
scene.add(ambientLight);
// Main directional light (key light)
const keyLight = new THREE.DirectionalLight(0xffffff, 1.2);
keyLight.position.set(10, 15, 10);
keyLight.castShadow = true;
keyLight.shadow.mapSize.width = 2048;
keyLight.shadow.mapSize.height = 2048;
keyLight.shadow.camera.near = 0.5;
keyLight.shadow.camera.far = 50;
keyLight.shadow.bias = -0.0001;
keyLight.shadow.radius = 4;
scene.add(keyLight);
// Fill light (softer, from opposite side)
const fillLight = new THREE.DirectionalLight(0x88aaff, 0.4);
fillLight.position.set(-10, 5, -10);
scene.add(fillLight);
// Accent light (back/rim lighting)
const rimLight = new THREE.DirectionalLight(0xff8844, 0.3);
rimLight.position.set(0, -5, 10);
scene.add(rimLight);
// Point light for glow effects
const glowLight = new THREE.PointLight(0xffd700, 0.5, 15);
glowLight.position.set(0, 3, 0);
glowLight.castShadow = true;
scene.add(glowLight);
// =====================
// FLOOR
// =====================
const floorGeometry = new THREE.PlaneGeometry(20, 20, 32, 32);
const floorMaterial = new THREE.MeshStandardMaterial({
    color: 0x1a1a3a,
    roughness: 0.8,
    metalness: 0.2
});
const floor = new THREE.Mesh(floorGeometry, floorMaterial);
floor.rotation.x = -Math.PI / 2;
floor.position.y = -0.5;
floor.receiveShadow = true;
scene.add(floor);
// Floor pattern/design
const floorPatternGeo = new THREE.PlaneGeometry(18, 18);
const floorPatternMat = new THREE.MeshBasicMaterial({
    color: 0x0f0f2f,
    side: THREE.DoubleSide
});
const floorPattern = new THREE.Mesh(floorPatternGeo, floorPatternMat);
floorPattern.rotation.x = -Math.PI / 2;
floorPattern.position.y = -0.45;
scene.add(floorPattern);
// =====================
// BEYBLADE PARTS CONSTRUCTION
// =====================
// Helper function for creating parts with shadows
function createPart(geometry, material, position = new THREE.Vector3(), rotation = new THREE.Euler()) {
    const mesh = new THREE.Mesh(geometry, material);
    mesh.position.copy(position);
    mesh.rotation.copy(rotation);
    mesh.castShadow = true;
    mesh.receiveShadow = true;
    return mesh;
}
// =====================
// LAYER (Upper disk - the largest part)
// =====================
// Layer base with metallic finish
const layerOuter = new THREE.Mesh(new THREE.TorusGeometry(4, 0.6, 16, 64), new THREE.MeshStandardMaterial({
    color: 0xd4af37,
    roughness: 0.3,
    metalness: 0.7,
    emissive: 0x1a1a2e,
    emissiveIntensity: 0.1
}));
layerOuter.rotation.x = Math.PI / 2;
layerOuter.position.y = 4;
layerOuter.castShadow = true;
layerOuter.receiveShadow = true;
scene.add(layerOuter);
// Layer decorative rings
for (let i = 0; i < 3; i++) {
    const ringGeo = new THREE.TorusGeometry(3.8 - i * 0.5, 0.3, 12, 32);
    const ringMat = new THREE.MeshStandardMaterial({
        color: i % 2 === 0 ? 0xc0c0c0 : 0x8b7355,
        roughness: 0.5
    });
    const ring = new THREE.Mesh(ringGeo, ringMat);
    ring.rotation.x = Math.PI / 2;
    ring.position.y = 4 + i * 0.4;
    ring.rotation.z = (Math.PI / 6) * i;
    ring.castShadow = true;
    scene.add(ring);
}
// =====================
// FRAME (Middle ring - holds the blade)
// =====================
// Frame base
const frame = new THREE.Mesh(new THREE.TorusGeometry(2.5, 0.8, 16, 48), new THREE.MeshStandardMaterial({
    color: 0xcd7f32,
    roughness: 0.4,
    metalness: 0.6
}));
frame.rotation.x = Math.PI / 2;
frame.position.y = 2;
frame.castShadow = true;
frame.receiveShadow = true;
scene.add(frame);
// Frame engravings - small details
for (let i = 0; i < 8; i++) {
    const engraving = new THREE.Mesh(new THREE.TorusGeometry(2.3, 0.15, 8, 16), new THREE.MeshStandardMaterial({ color: 0x555555, metalness: 0.8 }));
    engraving.rotation.x = Math.PI / 2;
    engraving.position.y = 2.1;
    engraving.rotation.z = (Math.PI / 4) * i;
    engraving.opacity = 0.8;
    engraving.transparent = true;
    scene.add(engraving);
}
// =====================
// DISC (Bottom disk - weight disk)
// =====================
const disc = new THREE.Mesh(new THREE.CylinderGeometry(3, 3, 0.8, 32), new THREE.MeshStandardMaterial({
    color: 0x2c3e50,
    roughness: 0.2,
    metalness: 0.9
}));
disc.rotation.x = Math.PI / 2;
disc.position.y = 1;
disc.castShadow = true;
disc.receiveShadow = true;
scene.add(disc);
// Disc weight rings
for (let i = 0; i < 4; i++) {
    const weightRing = new THREE.Mesh(new THREE.TorusGeometry(2.8 + i * 0.2, 0.2, 12, 32), new THREE.MeshStandardMaterial({
        color: i % 2 === 0 ? 0x34495e : 0x2c3e50,
        roughness: 0.3
    }));
    weightRing.rotation.x = Math.PI / 2;
    weightRing.position.y = 1.1;
    weightRing.rotation.z = (Math.PI / 4) * i;
    weightRing.scale.y = 0.6; // Flatten
    scene.add(weightRing);
}
// =====================
// BLADE (The performance tip)
// =====================
// Blade base - angled for aerodynamic look
const blade = new THREE.Mesh(new THREE.ConeGeometry(1.5, 6, 32), new THREE.MeshStandardMaterial({
    color: 0xe74c3c,
    roughness: 0.5,
    metalness: 0.1
}));
blade.rotation.x = Math.PI / 4; // Angled
blade.rotation.z = Math.PI / 8; // Slight twist
blade.position.y = -2.5;
blade.castShadow = true;
blade.receiveShadow = true;
scene.add(blade);
// Blade edges - serrated look
for (let i = 0; i < 6; i++) {
    const edge = new THREE.Mesh(new THREE.OctahedronGeometry(0.3, 0), new THREE.MeshStandardMaterial({ color: 0xc0392b }));
    edge.position.set(Math.sin((Math.PI / 3) * i) * 3.5, -Math.cos((Math.PI / 3) * i) * 3.5 + 0.3, Math.cos((Math.PI / 3) * i) * 3.5);
    edge.rotation.z = (Math.PI / 3) * i;
    edge.scale.set(1, 0.3, 1);
    scene.add(edge);
}
// Blade tip - sharp point
const tip = new THREE.Mesh(new THREE.ConeGeometry(0.2, 2, 16), new THREE.MeshStandardMaterial({ color: 0x9b59b6 }));
tip.position.set(0, -4.8, 0);
tip.rotation.x = Math.PI;
scene.add(tip);
// =====================
// ENERGY RING (Outer ring - visual element)
// =====================
const energyRing = new THREE.Mesh(new THREE.TorusGeometry(5, 0.5, 16, 48), new THREE.MeshStandardMaterial({
    color: 0xFF69B4,
    emissive: 0xFF1493,
    emissiveIntensity: 0.4,
    roughness: 0.1
}));
energyRing.rotation.x = Math.PI / 2;
energyRing.position.y = 5.5;
energyRing.castShadow = true;
energyRing.receiveShadow = true;
scene.add(energyRing);
// Energy ring glow effect - using MeshBasicMaterial for glow
const glowGeo = new THREE.TorusGeometry(5.2, 0.8, 8, 32);
const glowMat = new THREE.MeshBasicMaterial({
    color: 0xFF69B4,
    transparent: true,
    opacity: 0.15
});
const glow = new THREE.Mesh(glowGeo, glowMat);
glow.rotation.x = Math.PI / 2;
scene.add(glow);
// =====================
// CORE (Center focus)
// =====================
const core = new THREE.Mesh(new THREE.SphereGeometry(0.8, 32, 32), new THREE.MeshStandardMaterial({
    color: 0xf1c40f,
    emissive: 0xf1c40f,
    emissiveIntensity: 0.5
}));
core.position.y = 1.5;
core.castShadow = true;
core.receiveShadow = true;
scene.add(core);
// Core details
for (let i = 0; i < 6; i++) {
    const detail = new THREE.Mesh(new THREE.OctahedronGeometry(0.3), new THREE.MeshStandardMaterial({ color: 0xecf0f1 }));
    detail.position.set(Math.sin(i * Math.PI) * 1.2, Math.cos(i * Math.PI) * 1.2, 0);
    scene.add(detail);
}
// =====================
// ANIMATION LOOP
// =====================
let time = 0;
function animate() {
    requestAnimationFrame(animate);
    time += 0.016;
    // Rotate all parts at different speeds for dynamic visual
    layerOuter.rotation.z += 0.01;
    layerOuter.rotation.x += 0.005;
    frame.rotation.z += 0.02;
    frame.rotation.x += 0.01;
    disc.rotation.z -= 0.015;
    blade.rotation.z += 0.04;
    blade.rotation.x += 0.01;
    energyRing.rotation.z += 0.02;
    energyRing.rotation.x += 0.01;
    core.rotation.y += 0.01;
    core.rotation.z += 0.02;
    // Glowing pulse effect
    glowLight.intensity = 0.3 + 0.2 * Math.sin(time * 3);
    glow.material.opacity = 0.1 + 0.05 * Math.sin(time * 2);
    // Subtle camera orbit
    controls.autoRotate = true;
    controls.autoRotateSpeed = -0.5;
    controls.update();
    renderer.render(scene, camera);
}
animate();
// =====================
// RESIZE HANDLER
// =====================
window.addEventListener('resize', () => {
    camera.aspect = window.innerWidth / window.innerHeight;
    camera.updateProjectionMatrix();
    renderer.setSize(window.innerWidth, window.innerHeight);
});
// Keyboard controls for camera switching
window.addEventListener('keydown', (e) => {
    if (e.code === 'KeyC') {
        // Cycle camera views
        const views = ['top', 'side', 'front', 'isometric'];
        const currentIndex = views.findIndex(v => Math.abs(camera.position.x - cameraPositions[v].x) < 0.1 &&
            Math.abs(camera.position.y - cameraPositions[v].y) < 0.1 &&
            Math.abs(camera.position.z - cameraPositions[v].z) < 0.1);
        const nextIndex = (currentIndex + 1) % views.length;
        const nextView = views[nextIndex];
        const target = cameraPositions[nextView];
        const start = camera.position.clone();
        const duration = 1000;
        const startTime = performance.now();
        function animateCamera() {
            const elapsed = performance.now() - startTime;
            const progress = Math.min(elapsed / duration, 1);
            camera.position.lerpVectors(start, target, progress);
            camera.lookAt(0, 0, 0);
            if (progress < 1) {
                requestAnimationFrame(animateCamera);
            }
        }
        animateCamera();
    }
});
// Auto-switch camera views every 5 seconds
setInterval(() => {
    const views = ['top', 'side', 'front', 'isometric'];
    const randomView = views[Math.floor(Math.random() * views.length)];
    const target = cameraPositions[randomView];
    const start = camera.position.clone();
    const duration = 1000;
    const startTime = performance.now();
    function animateCamera() {
        const elapsed = performance.now() - startTime;
        const progress = Math.min(elapsed / duration, 1);
        camera.position.lerpVectors(start, target, progress);
        camera.lookAt(0, 0, 0);
        if (progress < 1) {
            requestAnimationFrame(animateCamera);
        }
    }
    animateCamera();
}, 5000);
console.log('Beyblade 3D Scene initialized! Controls:');
console.log('- Mouse drag: rotate camera');
console.log('- Scroll: zoom in/out');
console.log('- Press C key to cycle camera views manually');
console.log('- Auto camera switches every 5 seconds');
//# sourceMappingURL=beyblade3D.js.map