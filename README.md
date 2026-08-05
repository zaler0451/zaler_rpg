## A First-Person RPG built in Godot
  
This repository catalogues my progress on a 3D roleplaying game, currently in early development. The project is divided into two main sections, indicated by the two top-level directories:
  
[godot/](godot) contains the game project itself, built using the [Godot Game Engine](https://github.com/godotengine/godot). Included with the raw code is a test map intended to demonstrate the capabilities of the game's systems as they currently sit. All of the core gameplay systems are implemented and playable. Also included are shaders, a sample environment, and other assets, which should give an impression of the final look of the game.

[blender/](blender) contains the original project files for these assets, created in [Blender](https://projects.blender.org/blender/blender.git). Textures for these assets were procedurally generated via custom shaders, which are also included (the "generator" materials).

Almost all content in this repo (code, models, textures, etc) was created from scratch by me. There are a few places where I repurposed a significant amount of code or a nontrivial concept from an online source; these locations have been indicated with code comments. No LLMs or AI-powered programming tools were used to generate code, art, or text, though I sometimes referenced the auto-generated Google AI Search Summary for answers to technical questions.

### Project History

For a long time, I've been an aspiring software engineer and a hobbyist game developer. I find the interlocking systems within complex software to be strangely beautiful, and games, aside from being fun, are enormously complex. Before the summer of 2026, I'd never had the opportunity to spend more than a few weeks working on a single personal project. In late May, I decided that this was the perfect chance to really dedicate myself to making something interesting.

In December 2025, I spent a week working on the mechanical foundations of an RPG. I wanted to see how much I could get done in a very limited amount of time; the RPG is possibly the most systems-heavy video game genre short of the Immersive Sim, so the project presented an interesting challenge. This summer, I decided to pick up where I left off. From the start of June, I spent another four weeks improving and adding mechanics, three weeks on art, and one week on final debugging and demonstration content. In total, approximately two months of work, prior to the initial public release.

Overall, I would say that my time spent working on this project has been extremely valuable for me. I've learned an enormous amount about project management and best practices for software development; having to stick with one program for an extended period of time teaches you a lot about why certain conventions exist and how they can be best utilized to your advantage. 

One of the most informative periods of development was actually the first week after I returned to my code; reassessing my work in the context of a long-term project rather than a short-term experiment, I discovered that most of it had to be rewritten. Specifically, I had serious issues with tight coupling. Rather than self-managing via inheritance, my menus were directly managed via a separate script, which was difficult to expand to support new menus and required an explicit reference to every UI element. Similarly, there was no separation between inventory and inventory display; every item within an item slot was actually stored within the script managing that slot, meaning it was impossible to easily display a single inventory in multiple different ways. Fixing these issues, and others like them, forced me to think systematically in a way I hadn't before.

blender and godot
