# **Technical Design and Architectural Synthesis for Project: Iron Velocity**

The development of a high-fidelity 2D side-scrolling run-and-gun platformer requires an intricate understanding of the psychological and mechanical levers that define "game-feel." Project: Iron Velocity is engineered as a contemporary evolution of the arcade legacy, specifically synthesizing the tactile "crunch" of the Metal Slug series with the kinetic "snap" of Contra. By utilizing the Godot 4.x engine, the technical architecture focuses on precise physics, responsive state management, and an absurd but cohesive protagonist—Nikita Boar—who embodies the aggressive, hyper-growth ethos of a tech-corporate hybrid. This document serves as a comprehensive Game Design Document (GDD) and technical blueprint, outlining the multidisciplinary research and synthesis required to achieve an "arcade-perfect" experience.

## **The Anatomy of Arcade Feel: Mechanical Deconstruction and Synthesis**

To establish the "Iron Velocity Feel," the design must first isolate the variables that contribute to the distinct personalities of its primary inspirations. Metal Slug and Contra represent two divergent philosophies of 2D combat: one rooted in mechanical weight and environmental friction, the other in instantaneous response and zero-inertia movement.

### **The Metal Slug Paradox: Weight Through Feedback**

Metal Slug is often praised for its "heavy" impact, yet the movement of the player character is relatively agile. The sensation of weight is actually an emergent property of high-intensity feedback loops rather than sluggish physics. Central to this is the concept of hit-stop, or hit-lag, where the game state freezes for a specified duration upon a successful collision.1 This temporal pause—typically lasting between two and six frames depending on the weapon’s power—allows the player’s visual system to register the impact before the animation continues. This sells the power of the protagonist’s weaponry, creating a "crunchy" sensation that feels physically rewarding.1

The intensity of screenshake in Metal Slug is not a monolithic effect but a variable tied to the mass and velocity of the exploding object. Large explosions, such as those from heavy tanks or bosses, trigger low-frequency, high-amplitude displacement vectors in the Camera2D, while smaller grenade impacts generate high-frequency jitter.2 Furthermore, the series utilizes "animation staggering" to ensure that the environment feels organic. By decorrelating the timers for muzzle flashes, explosion frames, and enemy hit-reactions, the game avoids the mechanical repetition common in lower-budget titles.4

In the context of movement, Metal Slug employs a slight acceleration and deceleration curve, providing a sense of momentum. However, the most critical "feel" element is the automatic melee proximity logic. When an enemy enters a specific pixel range (approximately 20 to 40 pixels depending on the character), the primary fire action is automatically replaced by a knife or hand-to-hand strike.5 This seamless transition ensures that the flow of combat is never interrupted by button-mapping complexity, allowing for the aggressive, high-speed aggression that defines the franchise.7

### **The Contra Axiom: Instantaneous Precision**

Contra, particularly the Hard Corps and Super C entries, operates on a philosophy of absolute control. The physics model is characterized by instantaneous acceleration and zero friction; the character achieves maximum horizontal velocity (![][image1]) in a single frame and ceases all motion the moment the input is released.8 This "snappy" control is essential for navigating the dense "bullet hell" patterns of later levels, where a single pixel of overshoot results in a loss of life.

The 8-way aiming system in Contra is the primary interface between the player and the game world. It requires the ability to fire along cardinal and diagonal axes while maintaining movement. This logic is often implemented by decoupling the character’s torso from the legs, allowing the player to run forward while firing at a ![][image2] angle upward or downward.8 Variable jump heights are achieved by monitoring the duration of the jump input. If the player releases the button before the apex, the upward velocity is truncated—often by multiplying the current ![][image3] by a factor such as ![][image4] or by snapping the gravity constant to a higher value—allowing for granular control over the vertical arc.10

### **Synthesizing the Iron Velocity Feel**

The "Iron Velocity Feel" is the deliberate fusion of these two styles. It utilizes the zero-inertia movement logic of Contra to provide the player with a sense of "super-soldier" responsiveness, while layering the hit-stop, screenshake, and particle density of Metal Slug over every combat interaction to provide visceral satisfaction. The following table defines the target physics and feedback constants for the Godot 4.x implementation.

| Mechanical Category | Parameter | Iron Velocity Target Value | Reference Origin |
| :---- | :---- | :---- | :---- |
| **Physics** | Horizontal Velocity | 480 px/s | Contra 8 |
| **Physics** | Acceleration Time | 0.0s (Instant) | Contra 8 |
| **Physics** | Friction / Deceleration | 0.0s (Instant) | Contra 8 |
| **Physics** | Gravity Constant (![][image5]) | 1800 px/s² | Synthesis 13 |
| **Feedback** | Small Hit-Stop | 0.06s (4 frames @ 60fps) | Metal Slug 1 |
| **Feedback** | Large Hit-Stop | 0.15s (9 frames @ 60fps) | Metal Slug 1 |
| **Feedback** | Screenshake (Standard) | 3.5 px Impulse | Metal Slug 3 |
| **Feedback** | Screenshake (Explosion) | 12.0 px Impulse | Metal Slug 3 |
| **Animation** | Melee Proximity Range | 32 pixels | Metal Slug 5 |

By implementing these values within Godot’s CharacterBody2D physics loop, Iron Velocity achieves a state of "kinetic frictionlessness" during movement, which is then punctuated by "temporal friction" (hit-stop) during combat.

## **Protagonist Deep Dive: Nikita Boar**

The protagonist, Nikita Boar, is a bio-enhanced hog serving as a high-ranking "Aggressive Growth Officer" in a tech-corporate dystopia. His character design is a mechanical reflection of the Nikita Bier persona—leveraging themes of viral growth, anonymous validation, and market disruption.14

### **Passive Ability: Corporate Hogging**

"Corporate Hogging" is a resource-acquisition mechanic that rewards the player for maintaining a high "market share" of the level’s resources. When Nikita Boar collects power-ups, ammo crates, or currency in rapid succession, he triggers a **Synergy Bonus**. This state increases the character’s "Viral Radius"—a visible circular shader effect that follows the character.

Enemies caught within the Viral Radius suffer from **Disruption**. Mechanically, disruption is implemented as a pixelation shader that degrades the enemy’s sprite resolution and slows their internal processing timer.17 This mimics the concept of a "DDoS attack" on the enemy's biological systems. The more resources Nikita "hogs," the larger and more intense this radius becomes, effectively turning the protagonist into a walking dead-zone for adversarial logic. This ability incentivizes the player to keep moving and collecting, aligning with the "run" in run-and-gun.19

### **The Signature Ability: The Iron Tusk Rush**

Replacing the standard dodge roll, the "Iron Tusk Rush" is a high-velocity dash that emphasizes offensive utility over defensive evasion. During the rush, Nikita Boar’s CharacterBody2D enters a specific DASH state, granting invincibility frames (i-frames) and enabling a high-damage collision shape on his tusks.

The Godot logic for the Tusk Rush is structured as follows:

1. **Input Handling**: A dash action is detected. The state machine checks if the TuskRush is off cooldown.  
2. **Velocity Override**: The character’s horizontal velocity is set to ![][image6] px/s.  
3. **Collision Logic**: The character’s main collision layer is modified to ignore projectile layers, while an Area2D tusk-hitbox is enabled.  
4. **Melee Transition**: If the Area2D detects a "Hurtbox" group, the dash velocity is immediately halted, and the character transitions into the MELEE state for a high-impact finisher.  
5. **Cooldown**: A Timer node manages the 1.5-second reset period.

This ability allows the player to "blitz" through enemy lines, mirroring the aggressive school-by-school rollout strategies used by Bier to achieve market saturation.15

### **The Melee System: Disruptive Knife**

Project: Iron Velocity adopts the "Metal Slug Rules" for melee, where the knife is a contextual tool rather than a separate button. This is implemented using a proximity-based Area2D called MeleeZone. When an enemy enters the MeleeZone, a boolean can\_melee is set to true.20

When the player presses the fire button while can\_melee is true, the AnimationTree triggers the "Slice" animation. To sell the "Disruption" theme, the knife strike does not just deal damage; it triggers a **Code Leak** shader effect. This shader manipulates the enemy's UV coordinates to create a "digital melting" look, where pixels appear to drop vertically as if the enemy's code is being deleted in real-time.23 The hit-stop duration for a melee strike is set significantly higher (![][image7]s) than standard bullets to emphasize the finality of the move.

### **The 8-Way Aiming Animation Tree**

The skeletal structure of Nikita Boar is designed to support independent upper and lower body movement. In Godot 4.x, this is managed via an AnimationTree node with an AnimationNodeBlendTree root.25

**The Skeletal Structure**:

* **Root Bone**: Handles global position.  
* **Hip Bone**: The parent for the "Legs" subgroup.  
* **Spine Bone**: The parent for the "Torso," "Arms," and "Head."

**The Animation Tree Setup**:

1. **Locomotion Node**: A BlendSpace1D that handles Idle and Run animations for the legs.  
2. **Aiming Matrix**: A BlendSpace2D containing 8 points representing the cardinal and diagonal aim directions. Each point contains a single-frame animation of the torso and arms.25  
3. **Blend2 Node**: This node combines the Locomotion and Aiming branches. Crucially, the **Filter** property is enabled on the Aiming branch to affect only the Spine bone and its descendants.26  
4. **Muzzle Marker**: A Marker2D is attached to the weapon’s "Muzzle" bone. In the script, the position and rotation of this marker are used to instantiate projectiles, ensuring they perfectly align with the 8-way aim vector even while running.25

This configuration allows Nikita to maintain a fluid run cycle while his upper body swivels to track targets with the precision of a Contra protagonist.

## **Godot Architecture and "The Juice": Technical Engineering**

A successful arcade game is built on a foundation of optimized code and dense feedback loops. The architecture of Iron Velocity utilizes the modularity of Godot 4.x to ensure that systems remain performant despite the visual chaos.

### **Modular State Machine (FSM)**

The player’s logic is encapsulated in a node-based Finite State Machine. Each state is a dedicated node under the StateMachine parent, allowing for clean separation of concerns.28

**State Transition Diagram Logic**:

* **Idle**: Transitions to Run on movement input, Jump on jump input, and TuskRush on dash input.  
* **Run**: Transitions to Idle on zero velocity, Jump on jump input, and Crouch on down input.  
* **Jump (Ascend/Descend)**: The vertical velocity ![][image3] determines whether the "Ascend" or "Descend" animation is played. Transitions to Run or Idle upon is\_on\_floor().  
* **Crouch/Prone**: Limits horizontal velocity and shifts the collision shape to a lower height.  
* **Tusk Rush (Special)**: Grants i-frames and sets velocity to a constant dash speed. Transitions to Melee on contact.  
* **Hurt**: Plays the hit-reaction animation and triggers a global Engine.time\_scale slow-down.  
* **Die**: Disables all collision and triggers the explosion particle system.

**State Machine Implementation Snippet**:

GDScript

\# Inside the player's \_physics\_process  
func \_physics\_process(delta):  
    current\_state.physics\_update(delta)  
    \# The state directly modifies the CharacterBody2D.velocity  
    move\_and\_slide()

This structure ensures that movement logic (like Contra's zero-friction) is only active in the Run state, while dash-specific physics are isolated in the TuskRush state.13

### **Optimized Projectile System: The ProjectileManager**

Handling hundreds of projectiles requires an optimized approach that avoids the overhead of standard scene instantiation where possible. Iron Velocity uses a ProjectileManager singleton.30

**The Architecture**:

1. **Node Structure**: The ProjectileManager is a Node2D that acts as a container.  
2. **Projectile Node**: Each projectile is an Area2D with a Sprite2D, CollisionShape2D, and a VisibleOnScreenNotifier2D.32  
3. **Cleanup Pattern**: The screen\_exited signal of the VisibleOnScreenNotifier2D is connected to a queue\_free() call. To avoid the "one-frame delay" issue where projectiles are deleted before they can appear, the is\_on\_screen() check is ignored during the first frame of instantiation.30  
4. **Class Hierarchy**:  
   * StandardBullet: Linear ![][image8] movement. Simple spark on impact.  
   * LaserBeam: Utilizes a RayCast2D to find the first collision point, drawing a Line2D with a glowing shader.  
   * ExplosiveRocket: Moves via a Tween for a "ramping up" acceleration feel. Spawns an ExplosionArea on hit.

### **The Juice Loop: Defining the Feedback Blueprint**

"Juice" is the non-functional decoration that provides the arcade feel. In Iron Velocity, every event is tied to a specific feedback function.

#### **Shot Fired (Large Gun)**

* **Camera Shake**: A Vector2 impulse is applied to the camera’s trauma variable, using a power of ![][image9] for the decay calculation.3  
* **Recoil**: The character’s velocity.x is pushed backward by ![][image10] pixels per frame for ![][image11]s.34  
* **Particles**: A GPUParticles2D system emits 20-30 smoke/casing particles with a high initial velocity and a 1.2-second lifetime.

#### **Enemy Hit**

* **Shader Flash**: The enemy's material is toggled to a "WhiteFlash" shader for ![][image12]s.35  
* **Hit-Stop**: The global Engine.time\_scale is set to ![][image13] for ![][image14]s, then lerped back to ![][image15].1  
* **Impact Spark**: A small, high-velocity particle burst is spawned at the contact point, using the CollisionShape2D's normal to determine the burst direction.

#### **Enemy Death**

* **Explosion**: A multi-layered explosion is triggered, featuring a central "Flash" sprite and a secondary ring of "Debris" particles.  
* **Physics Interaction**: If the enemy is a "Heavy" type, it spawns a RigidBody2D husk that can collide with other enemies before disappearing.  
* **Staggered Animation**: Following Metal Slug's design, each enemy's death explosion has a random frame offset to ensure visual variety.4

## **Level Design and Adversarial Archetypes: The Corporate Dystopia**

The levels of Iron Velocity represent the thematic lifecycle of a tech-startup, moving from the pristine "Sandbox" to the brutal "Core."

### **Area 1: The Startup Sandbox**

The Sandbox is a bright, minimalist office environment. The primary design goal is to introduce the 8-way aiming system through horizontal and vertical encounters. The verticality is limited to small platforms (desks, server racks) that can be traversed with a single jump.

**Camera Scrolling**: Uses **Single Static Line Scrolling**. The camera remains fixed until Nikita reaches the "red line" at ![][image16] of the screen width, after which it scrolls forward. It never scrolls backward, forcing the player into the "market expansion" mindset.38

### **Area 2: The Disruption District**

A neon-soaked urban sprawl where the "code" of the city is visibly breaking. This level introduces more complex platforming, requiring the player to use the Tusk Rush to cross large gaps or bypass moving laser grids.

**Camera Scrolling**: Transitions to **Limited Scrolling**. The player enters an "Arena" (e.g., a high-frequency trading floor), and the camera locks at the boundaries. The screen only unlocks once a specific "Market Penetration" (kill count) is reached, triggering a **Reposition Scrolling** snap to the next section.38

### **Area 3: The Venture Capital Core**

The final core is a high-tech fortress of obsidian and gold. The verticality is at its maximum, featuring "Liquidity Lifts" and gravity-reversing platforms. Environmental hazards include "Burn Rate" incinerators and "Dilution" pits.

**Enemy Placement**: Enemies invade from all directions (Top, Left, Right), requiring the player to utilize the full 360-degree rotation of the upper body while maintaining footing on small, precarious platforms.38

### **Adversarial Archetypes**

The enemies in Iron Velocity are designed to counter the "Iron Velocity Feel," forcing the player to switch between Contra precision and Metal Slug aggression.

| Archetype | Name | Mechanical Behavior | Design Philosophy |
| :---- | :---- | :---- | :---- |
| **Fodder** | Hacker-Soldier | 1 HP. Fires a single horizontal bullet. 7 | Designed for high-volume "crunch" feedback. |
| **Heavy** | Series A Mech | 50 HP. Fires a 3-way spread. Shielded front. | Forces the player to jump over and use the Tusk Rush from the rear. |
| **Shield** | NDA Barrier | Invincible from the front. Reflects standard bullets. | Requires a Disruptive Knife strike to "break the contract" and disable the shield. |
| **Drone** | Disruptor | High-speed aerial enemy. Moves in erratic sine waves. | Tests the 8-way diagonal aiming precision.8 |
| **Spawner** | Venture Bot | Non-combat. Spawns "Clutter" (desks/crates) that block movement. | Creates environmental puzzles that must be cleared to progress. |

The "Venture Bot" is a direct mechanical translation of Bier's "cold start" theory—it populates the "platform" (the level) with low-value clutter that prevents the player from achieving "scale" (speed), forcing a tactical cleanup phase before the run-and-gun can continue.39

## **Technical Synthesis and Performance**

Project: Iron Velocity is a multidisciplinary effort to map corporate satire onto the most fundamental elements of 2D action. By grounding the "feel" in the deconstructed physics of Metal Slug and Contra, and implementing those findings through Godot’s modular state machines and optimized projectile management, the game achieves an arcade-perfect kineticism. The protagonist, Nikita Boar, serves as both a thematic and mechanical anchor, his abilities reflecting the hyper-aggressive growth strategies of the tech world through high-speed dashes and disruptive system-breaches. Every frame of hit-stop and every pixel of screen-shake is engineered to ensure that Project: Iron Velocity resonates with the weight and precision of the arcade classics it seeks to surpass.

#### **Works cited**

1. Hitstop/Hitfreeze/Hitlag/Hitpause/Hitshit \- Celia Wagar's CritPoints, accessed April 22, 2026, [https://critpoints.net/2017/05/17/hitstophitfreezehitlaghitpausehitshit/](https://critpoints.net/2017/05/17/hitstophitfreezehitlaghitpausehitshit/)  
2. Metal Slug's animation is insane \- YouTube, accessed April 22, 2026, [https://www.youtube.com/watch?v=KBamrstR2fs](https://www.youtube.com/watch?v=KBamrstR2fs)  
3. Screen Shake :: Godot 4 Recipes \- KidsCanCode, accessed April 22, 2026, [https://kidscancode.org/godot\_recipes/4.x/2d/screen\_shake/index.html](https://kidscancode.org/godot_recipes/4.x/2d/screen_shake/index.html)  
4. Metal Slug: A Case Study in Animation Staggering : r/gamedev \- Reddit, accessed April 22, 2026, [https://www.reddit.com/r/gamedev/comments/1oih4wh/metal\_slug\_a\_case\_study\_in\_animation\_staggering/](https://www.reddit.com/r/gamedev/comments/1oih4wh/metal_slug_a_case_study_in_animation_staggering/)  
5. Weapons | Metal Slug Wiki \- Fandom, accessed April 22, 2026, [https://metalslug.fandom.com/wiki/Weapons](https://metalslug.fandom.com/wiki/Weapons)  
6. Melee weapons need a buff :: Metal Slug Tactics Algemene discussies \- Steam Community, accessed April 22, 2026, [https://steamcommunity.com/app/1590760/discussions/0/4633736723121106428/?l=dutch\&ctp=2](https://steamcommunity.com/app/1590760/discussions/0/4633736723121106428/?l=dutch&ctp=2)  
7. Help with Metal Slug style Enemy AI \[C++\] : r/gamedev \- Reddit, accessed April 22, 2026, [https://www.reddit.com/r/gamedev/comments/1o4oz8/help\_with\_metal\_slug\_style\_enemy\_ai\_c/](https://www.reddit.com/r/gamedev/comments/1o4oz8/help_with_metal_slug_style_enemy_ai_c/)  
8. Contra (video game) | Ultimate Pop Culture Wiki, accessed April 22, 2026, [https://ultimatepopculture.fandom.com/wiki/Contra\_(video\_game)](https://ultimatepopculture.fandom.com/wiki/Contra_\(video_game\))  
9. A little question about shooting and movement : r/contra \- Reddit, accessed April 22, 2026, [https://www.reddit.com/r/contra/comments/1hf191j/a\_little\_question\_about\_shooting\_and\_movement/](https://www.reddit.com/r/contra/comments/1hf191j/a_little_question_about_shooting_and_movement/)  
10. Variable height jumping in side scrollers \- Game Development Stack Exchange, accessed April 22, 2026, [https://gamedev.stackexchange.com/questions/13277/variable-height-jumping-in-side-scrollers](https://gamedev.stackexchange.com/questions/13277/variable-height-jumping-in-side-scrollers)  
11. How do you handle variable jump height based on how much the button was pressed? : r/Unity3D \- Reddit, accessed April 22, 2026, [https://www.reddit.com/r/Unity3D/comments/1ki4i23/how\_do\_you\_handle\_variable\_jump\_height\_based\_on/](https://www.reddit.com/r/Unity3D/comments/1ki4i23/how_do_you_handle_variable_jump_height_based_on/)  
12. How to achieve variable jump height in an elegant and natural way, accessed April 22, 2026, [https://gamedev.stackexchange.com/questions/184708/how-to-achieve-variable-jump-height-in-an-elegant-and-natural-way](https://gamedev.stackexchange.com/questions/184708/how-to-achieve-variable-jump-height-in-an-elegant-and-natural-way)  
13. CharacterBody2D — Godot Engine (stable) documentation in English, accessed April 22, 2026, [https://docs.godotengine.org/en/stable/classes/class\_characterbody2d.html](https://docs.godotengine.org/en/stable/classes/class_characterbody2d.html)  
14. How to Build Successful Social Apps: Lessons from Nikita Bier, Creator of TBH and Gas, accessed April 22, 2026, [https://medium.com/@illyism/how-to-build-successful-social-apps-lessons-from-nikita-bier-creator-of-tbh-and-gas-11c564ece467](https://medium.com/@illyism/how-to-build-successful-social-apps-lessons-from-nikita-bier-creator-of-tbh-and-gas-11c564ece467)  
15. Why Every App Nikita Bier Touches Finds Viral Success \- Synergy Labs, accessed April 22, 2026, [https://www.synergylabs.co/blog/why-every-app-nikita-bier-touches-finds-viral-success](https://www.synergylabs.co/blog/why-every-app-nikita-bier-touches-finds-viral-success)  
16. How Influencers Like Nikita Bier Launch Viral Apps on a Budget \- Synergy Labs, accessed April 22, 2026, [https://www.synergylabs.co/fr/blog/how-influencers-like-nikita-bier-launch-viral-apps-on-a-budget](https://www.synergylabs.co/fr/blog/how-influencers-like-nikita-bier-launch-viral-apps-on-a-budget)  
17. How to pixelate some 3D objects and not others using a screenspace shader? How to render transparent objects into a pixelation screenspace shader? \- Shaders \- Godot Forum, accessed April 22, 2026, [https://forum.godotengine.org/t/how-to-pixelate-some-3d-objects-and-not-others-using-a-screenspace-shader-how-to-render-transparent-objects-into-a-pixelation-screenspace-shader/42068](https://forum.godotengine.org/t/how-to-pixelate-some-3d-objects-and-not-others-using-a-screenspace-shader-how-to-render-transparent-objects-into-a-pixelation-screenspace-shader/42068)  
18. Question about pixelation shader \- Godot Forum, accessed April 22, 2026, [https://forum.godotengine.org/t/question-about-pixelation-shader/130090](https://forum.godotengine.org/t/question-about-pixelation-shader/130090)  
19. Metal Slug Tactics Mixes Run and Gun with Turn Based Tactics and the Results are Fantastic \- Culture Combine, accessed April 22, 2026, [https://www.culturecombine.com/post/metal-slug-tactics-mixes-run-and-gun-with-turn-based-tactics-and-the-results-are-fantastic](https://www.culturecombine.com/post/metal-slug-tactics-mixes-run-and-gun-with-turn-based-tactics-and-the-results-are-fantastic)  
20. Melee attacks :: Godot 3 Recipes \- KidsCanCode, accessed April 22, 2026, [https://kidscancode.org/godot\_recipes/3.x/animation/melee\_attacks/index.html](https://kidscancode.org/godot_recipes/3.x/animation/melee_attacks/index.html)  
21. 2D Meele attack \- Programming \- Godot Forum, accessed April 22, 2026, [https://forum.godotengine.org/t/2d-meele-attack/107036](https://forum.godotengine.org/t/2d-meele-attack/107036)  
22. How do I Make A melee attack \- Programming \- Godot Forum, accessed April 22, 2026, [https://forum.godotengine.org/t/how-do-i-make-a-melee-attack/63947](https://forum.godotengine.org/t/how-do-i-make-a-melee-attack/63947)  
23. godot pixel shader transition \- KeiruaProd, accessed April 22, 2026, [https://www.keiruaprod.fr/blog/2024/05/30/godot-pixel-shader-transition.html](https://www.keiruaprod.fr/blog/2024/05/30/godot-pixel-shader-transition.html)  
24. Pixel Shader Script Help \- Godot Forum, accessed April 22, 2026, [https://forum.godotengine.org/t/pixel-shader-script-help/73784](https://forum.godotengine.org/t/pixel-shader-script-help/73784)  
25. Using AnimationTree — Godot Engine (latest) documentation in ..., accessed April 22, 2026, [https://docs.godotengine.org/en/stable/tutorials/animation/animation\_tree.html](https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html)  
26. Mixing two animations with bone filters for upper / lower body of armature \- Godot Forum, accessed April 22, 2026, [https://forum.godotengine.org/t/mixing-two-animations-with-bone-filters-for-upper-lower-body-of-armature/117058](https://forum.godotengine.org/t/mixing-two-animations-with-bone-filters-for-upper-lower-body-of-armature/117058)  
27. Help structuring AnimationTree to combine upper and lower body animations \- Godot Forum, accessed April 22, 2026, [https://forum.godotengine.org/t/help-structuring-animationtree-to-combine-upper-and-lower-body-animations/7384](https://forum.godotengine.org/t/help-structuring-animationtree-to-combine-upper-and-lower-body-animations/7384)  
28. Make a Finite State Machine in Godot 4 · GDQuest, accessed April 22, 2026, [https://www.gdquest.com/tutorial/godot/design-patterns/finite-state-machine/](https://www.gdquest.com/tutorial/godot/design-patterns/finite-state-machine/)  
29. State Machine best practice \- Programming \- Godot Forum, accessed April 22, 2026, [https://forum.godotengine.org/t/state-machine-best-practice/108704](https://forum.godotengine.org/t/state-machine-best-practice/108704)  
30. About "VisibleOnScreenNotifier2D" \- Help \- Godot Forum, accessed April 22, 2026, [https://forum.godotengine.org/t/about-visibleonscreennotifier2d/137232](https://forum.godotengine.org/t/about-visibleonscreennotifier2d/137232)  
31. why VisibleOnScreenNotifier2D works if initialized in \_ready() but not other fn? : r/godot, accessed April 22, 2026, [https://www.reddit.com/r/godot/comments/1kldea0/why\_visibleonscreennotifier2d\_works\_if/](https://www.reddit.com/r/godot/comments/1kldea0/why_visibleonscreennotifier2d_works_if/)  
32. VisibleOnScreenNotifier2D — Godot Engine (4.4) documentation in English, accessed April 22, 2026, [https://docs.godotengine.org/en/4.4/classes/class\_visibleonscreennotifier2d.html](https://docs.godotengine.org/en/4.4/classes/class_visibleonscreennotifier2d.html)  
33. VisibleOnScreenNotifier2D — Godot Engine (stable) documentation in English, accessed April 22, 2026, [https://docs.godotengine.org/en/stable/classes/class\_visibleonscreennotifier2d.html](https://docs.godotengine.org/en/stable/classes/class_visibleonscreennotifier2d.html)  
34. How do I add juice to my game? : r/godot \- Reddit, accessed April 22, 2026, [https://www.reddit.com/r/godot/comments/1l7knuu/how\_do\_i\_add\_juice\_to\_my\_game/](https://www.reddit.com/r/godot/comments/1l7knuu/how_do_i_add_juice_to_my_game/)  
35. Hit Flash Effect | Godot 4.4 Shader \- YouTube, accessed April 22, 2026, [https://www.youtube.com/watch?v=WjudIvoEQ-o](https://www.youtube.com/watch?v=WjudIvoEQ-o)  
36. How to make 2D sprites "flash" when hit? : r/godot \- Reddit, accessed April 22, 2026, [https://www.reddit.com/r/godot/comments/pdix1z/how\_to\_make\_2d\_sprites\_flash\_when\_hit/](https://www.reddit.com/r/godot/comments/pdix1z/how_to_make_2d_sprites_flash_when_hit/)  
37. Hitstop and Camera Shake : r/SoloDevelopment \- Reddit, accessed April 22, 2026, [https://www.reddit.com/r/SoloDevelopment/comments/1rny9uc/hitstop\_and\_camera\_shake/](https://www.reddit.com/r/SoloDevelopment/comments/1rny9uc/hitstop_and_camera_shake/)  
38. Camera Moving Scene Scrolling in Metal Slug 3, accessed April 22, 2026, [https://shinerightstudio.com/posts/camera-moving-scene-scrolling-in-metal-slug-3/](https://shinerightstudio.com/posts/camera-moving-scene-scrolling-in-metal-slug-3/)  
39. Lessons from Nikita Bier \- Antoine Buteau, accessed April 22, 2026, [https://www.antoinebuteau.com/lessons-from-nikita-bier/](https://www.antoinebuteau.com/lessons-from-nikita-bier/)

[image1]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAA4AAAARCAYAAADtyJ2fAAAAiUlEQVR4XmNgGAW0AyxAzIjE10di4wR+QKwFxP+hfGYkNl7wFEojK76ExMYLDgHxRCT+QyQ2XgCyTRHK5mCAOB0ESoFYHYgfAbElEK+AisPBbiCuBWImIL6LJK4DpUEGgwIP5H8MoATEmuiCQMANxHPRBQmBl0C8Coh9gVgDTQ4vEIfSwiiiAwIA5ScRtPI00GkAAAAASUVORK5CYII=>

[image2]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABQAAAARCAYAAADdRIy+AAAAx0lEQVR4XmNgGAVAsAuNH4TEVgJiFSR+LxDPR+JjADsg/o8mBuLD8AUk8aNI7L1IbBSwjQHTwLtAzIwmBgIHkNiJSGw4uAmlsRmIDYB84wDEykA8CVWKgcEEiBWhbHQD3wDxcSCuAeJ3aHI4wWEkNrqBWUjsLUB8CImPFZxG46MbiAzKGPDLg0EmEs5hgGgAsTmBuAnKh4FaND5BwMaAqsEciA2R+A+BuA+JjxeAkgwo0F8D8XsgFoeKrwTiS1DxBVCxUUBDAADAwiuH2r1xkwAAAABJRU5ErkJggg==>

[image3]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAA0AAAASCAYAAACAa1QyAAAAl0lEQVR4XmNgGAWUAxYgZkTi6yOxsQI/INYC4v9QPjMSGyd4CqWRFV5CYuMEBUD8BIl/G4mNE/wC4iAkfjuUtmSAGAgCIGeLQNlg8A+IFaHsmUjiKgwIZy8AYnaEFAODDANE8hkDQjMIcAHxSiibYODAQBEQK0PZP5ElCIFrQHwMiOvRJXABmOlvUUQJgENAvIMBLQDIAgCuhBiMHjZjKwAAAABJRU5ErkJggg==>

[image4]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABMAAAARCAYAAAA/mJfHAAAA0klEQVR4XmNgGHFAD4gz0AWxABcktj4QsyHxweApEItD2R+BmBtJDh38R8LL0OQYBIH4HxJfC4g/IfHRwVwgZkYXhIEVQHwPic/IALEVFwAZhhPcBuKLaGL4DDsPxFuAuA+Ir6DJMTwC4gtoYvgM80RivwPiJiQ+wy4gvoYswIDfMGSwjQFNbS4Qf0biCzPgNuwQA6rcXiD+i8QHA2QFlUC8GIkPkjOHssuAmAdNzh+JDwZGQPyAARKoN1GlGK4DsRASHxRZ+4H4GxAXI4mPAjIAAAQeLEBROn3kAAAAAElFTkSuQmCC>

[image5]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAcAAAAPCAYAAAAoAdW+AAAAY0lEQVR4XmNgGMqAFYjF0QVB4CMQSwGxPBD/B2InmASIowDjQPlgwI3MAQJrIP4H43AwoEoeBuLJSHyG30BsA8SLGSAKhZElkQGyKQwnGCD2gkAmED9CkgNbHg/E84H4PrIEAELIEiohFAROAAAAAElFTkSuQmCC>

[image6]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAB0AAAARCAYAAAAhUad0AAABBElEQVR4XmNgGAV0BEHoAlAQDMTx6IJQYAvEseiCUIBPjuEKEP8D4v/oEkDwFEqbM0DktZHkfgExG5SNrhefHByIMGBK5gPxHyT+TgaEGg8gPokklwXE24mQQwHYLNUA4kdI/B4GhJoXQDwPSc6eSDkUgM1SdPANiM9B2SC1E5HkjKBihORQACFLTRgg8QQDILUTkPgGUDFCcigAn6VcQPwGTewnEE9D4psxIPTjk0MB+Cy9icQ+CKXXAvFmJHFQtoKFBD45FIDLUlhQgfBMKB8E+BhQDQKl7GQi5ODgCwMk+F4B8Vsgvg0Vh1mCjI9A5UAgFYiPA/F8IN6GJE5IbhQMMwAA2CBUxQoOSLAAAAAASUVORK5CYII=>

[image7]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABMAAAARCAYAAAA/mJfHAAAA10lEQVR4Xu2Rrw9BURzFv1QKgv9AEATFXyKriqLpMrqoaGRRxYbAzGZm0xQ/koDzffea8+48TOVsn+17zrnv+/buE/k5ZUDRDQNUAHk3vGsLknbegwh1rDDo21kXXkH0UYvEwIV8GhzIszri73TekZc2WJEPiXnjM+mnDcgPxTm7BBMOJHiZKz1X52ADxhzIZ8vKYu7apx6YOdm7ZSkwckNVCRzJJ+T1Mv17XfJnmj3xwxXQIq9djvxJzD01QBNMqfOUBWtQAwt/JXMQt7N2upyp2u6vL3QDVJ4wA6tM/i0AAAAASUVORK5CYII=>

[image8]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAC8AAAASCAYAAADLw4ffAAABS0lEQVR4Xu2VO0vEQBSFrw8ELdTSwkZQERtBwVK2FcTCTmTxJyjWNlaC/0DFwj+glaX2Ngp2InZq6wMFFV/nkhlz9pCVLbKYhXxwmHPPHZKZZLJrVlKSRVWDIrEIfQdl8aBB0diDDjUEXVBFsl1oRbJ/xZ/6pIbgQANL5vZp2Am1UT1BvlnMhLHekTnTwDLmzkPj1Oggn8VUA/qLZego+C/LvtcwNED1HLQBfQTfExu3YeSLXJDPk36rvc+OpRthrjUAJ9CWhs4qdEP1Ffk8uYdOqfaNTFMd2dfAkrm9Gjrv0ALVm+SV8wZUD1/ArNTOCGW+jnaqI/zG/Bv9xc/eUPDb3MiZV2g0eP/JiwtaCqPzRj4yZuncY244g5Y07yzdRDPwJ/YJPVryQb5AlzUzzNakjjxbcpy7tVEU1jVoJZ40aBX8T7KiYUkR+QETUUJrMEuDcwAAAABJRU5ErkJggg==>

[image9]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAcAAAASCAYAAACXScT7AAAAYElEQVR4XmNgGDhQDsRPgPg/EB9GltADYi8k/j8gvgzjtDJAdMBADxqfgQmJfYgBTRIZgCRM0QVBwASIf6ELggAXEL9BF4SBm0jsg0hssD0ToHgmlA8GMA4yPgKTpDcAAF5iGDt3ffBuAAAAAElFTkSuQmCC>

[image10]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAA8AAAAQCAYAAADJViUEAAAAvklEQVR4XmNgGNIgCImtBMQqSHwQ0APiDDQxOPiPhC+gyT0FYnEo+yMQcyPJgcFdIGZGFwQCQSD+h8TXAuJPSHwwAGnGBlYA8T0kPiMDxHUo4A0QHwfiGiB+hyR+G4gvIvFBAEMzMuhiQCg4x0BAMyh09yDx8xgQCpYC8X0kOSYkOTCoYoCEIgzMAuK/ULY0A6piQwYsAQbyGwjAAoQLSe4ZEAtA2SBLpJDk4KAaiFPQBaHACogrgZgVXWIIAgDd2CbdaqyP7gAAAABJRU5ErkJggg==>

[image11]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABMAAAARCAYAAAA/mJfHAAAAsElEQVR4XmNgGHFAD4gz0AXxgEx0ARh4CsTiUPZHIOZGkkMHd4H4HxD/R5cAAUEGiCQMaAHxJyQ+NhDCgMOwFUB8D4nPyIBDIRLAadhtIL6IJoZVIRLAadgjIL6AJoZVIRLAadguIL6GJoZVIRLAaVguEH9G4gsz4FCIBHAaBgLIEpVAvBiJD5IzR+KDAF7DjID4ARD3AfFNVCmG60AshMQHJZvXUPwOiOciyY0CEgEAKjEpKxdsabYAAAAASUVORK5CYII=>

[image12]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABoAAAARCAYAAADDjbwNAAABLklEQVR4Xu2Tv0tCURiGvxpchCAdnJoFB4kGWwqhpfbmJgkiaHPpnxBbGmuoIYwWA6Vwj7ZaihAihCCaUiFKKnvP9Rx773c7Tg0NPvDAed/v3nPu9YfImD8gCzd06WERrukSzNN6gdZDHmHKrtswTjNND8bsus8Dm51FNZNp+EU5AzuUmRV4SXkT1imbt5ykHOII3lOekOiTOp7gHuW8hK/97eMc0oTXqvMdZPodynO2czTgITyGFeoDWvBKdaMOKlOetZ0jTWvTL1GWc3jDhfgPeoe7lHPiv/YV3nGxBbuUk+K/+QSeUl6Vwa/Q8AZfaPYBLygH8Mbb8ICymbn/x5T8bGw4gwW7rlFvMPfNqC74Uh9gSdTrgluYoLwugyfdl+jmz7AKP+Gymo3553wDu9lCXXGDBVsAAAAASUVORK5CYII=>

[image13]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABMAAAARCAYAAAA/mJfHAAAA3ElEQVR4Xu2RMQtBURiGP4tFKQz+g0EyMMlqN5ukpPwAf0IsRgaLxaSIPyAbC0lJSlkxMeA9HLf3nhyDlbeeOs/73fPdulfk5xIFRbO0JAVyZvnKDoT1+QB8NDNzAV59vvFAJQCu5BFwJOdkwIS8BAbk0gFrco+8eaPOHjTJ02I8uwIzLsS+TPV18rjunGzBlAv5vKxGHtOdkxGYcyH2ZWfQIE+I8WwZnMhDYl/WBT3yrDz/rit8uQLa5GqW1Ge/uC8PQZ78EfUhN6AKlu6RLECQvADGoAX61P/zRe5a+y90tYWnsgAAAABJRU5ErkJggg==>

[image14]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABoAAAARCAYAAADDjbwNAAABQUlEQVR4Xu2SPUvDYBSFryhdBMEP6OToIiLiUCdx6OLg5qqLRVDBH+APcBVdBBcdOthFKAiVdnPyY6oOigpFFMXVCoIdrOcm9yXHN41TB4c+8NB7zk2TNKlIhzYwDlf8MoFpuOiXRhYu+KXjBaZtfoe9tPNpwJTNTV6Ae/vshl+8UPrhN+VRWKfMzMILymvwxOYlOEK7ObhKWQqwRrlL4nfqeIP7lGckOnbS5iHLFdhjc8ADvOJCki+k/Q5ld3LHk+VnOEZ9gC6rXvfXhbYpT1jnuISb1sXOoT/xxutiBxn6gncpZyQ69lDC96vo4/+E15YD1uEH5UFJvtARPKY8L+G/UGn1nVjHxQbMU9bdlM19Ep1YKcOczedwmHZ6w3uUA/SlPsItePd7JbdwgPIyPIMHsES98gpPJXxkRW/X4Z/zA8kSRLf4HxXnAAAAAElFTkSuQmCC>

[image15]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABMAAAARCAYAAAA/mJfHAAAArElEQVR4XmNgGJEgCF0AB7AF4lh0QRi4AsT/gPg/ugQW8AuI2aBsnOpFGPBIQoEHEJ9E4mcB8XYkPhwQY9gLIJ6HxLdnwKGHGMNA8hOR+EZQMQxArGETkPgGUDEMQIxhP4F4GhLfjAGHHmIMWwvEm5H4wQyQ2MUAuAwDiZlD2XwMqJp3AnEyEh8MvgDxGyB+BcRvgfg2ktx1IBZC4qcC8XEgng/E25DERwEZAADIoih+bWCPSAAAAABJRU5ErkJggg==>

[image16]: <data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABsAAAARCAYAAAAsT9czAAABbUlEQVR4Xu2UOyxEQRSGj3dBhCioFBSeIREakYjYRiRKhUKt0QqdDo1GqSRCR6NQbbMFQXaLFY9EREIjkSChEfznzj/Zc8fdinK/5Mv9z5y7M/fuzqxIiWT64SmsCRugIxwImYUz4SDog3PBWAV8ZH6CGxxTVuA18y9a4DvzOEwXWvIAm5lfYC3zKlxmnuK1Ttxbplkn8g3LmbfgPnMj/GJWuuEr8zpcZB7hVWkP6hij4hZTymwD7MJbU2vf39sFD5n9wylFvz5lT9wEB7AefsJq9m5gjtnjF1M24Zm4B1YyppfIucQnmIYfzPcwa3qKvdfSCYeZd+AaPC60HdsSn0A/4OsjeGF6SrHFLnmthM/MQ7CKOWJC4hOMmXoevplek+lZTkyeFHf2PCmTI+wEekauTG17S+J2q6UHDpq6AeaZ9S3bTC+iV9wW102i58oyAO/EbXX7EJ7wN1X8cdH98G+0hgOGBUn+GyvxN34AkoNGSpRH4C8AAAAASUVORK5CYII=>