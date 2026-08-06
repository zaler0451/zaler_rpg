# A First-Person RPG built in Godot
  
This repository catalogues my progress on a 3D roleplaying game, currently in early development. The project is divided into two main sections, indicated by the two top-level directories:
  
[godot/](godot) contains the game project itself, built using the [Godot Game Engine](https://github.com/godotengine/godot). Included with the raw code is a test map intended to demonstrate the capabilities of the game's systems as they currently sit. All of the core gameplay systems are implemented and playable. Also included are shaders, a sample environment, and other assets, which should give an impression of the final look of the game.

[blender/](blender) contains the original project files for these assets, created in [Blender](https://projects.blender.org/blender/blender.git). Textures for these assets were procedurally generated via custom shaders, which are also included (the "generator" materials).

Almost all content in this repo (code, models, textures, etc) was created from scratch by me. There are a few places where I repurposed a significant amount of code or a nontrivial concept from an online source; these locations have been indicated with code comments. No LLMs or AI-powered programming tools were used to generate code, art, or text, though I sometimes referenced the auto-generated Google AI Search Summary for answers to technical questions.

## Installation

No installation per se is required for either the Blender or Godot project files. They do not have any dependencies aside from the applications themselves; no third-party plugins or libraries were used in either case.  
  
This project was developed and tested on an Apple Silicon MacBook. The project files are not platform specific, but there may be issues present on other platforms that I was unable to test for.

To obtain a local copy of this repository, either clone it via git, or click "Code > Download ZIP" on the main GitHub page. The total uncompressed file size is approximately 50MB.

**Blender**  
Recommended Version: 5.1.2  
In order to open the main Blender project file:
* Launch Blender
* Click "File > Open"
* Navigate to the project folder
* Navigate to "blender/area_1/bar.blend", click it, and click "Open"

**Godot**  
Recommended Version: 4.5.1  
In order to open the Godot project file:
* Launch Godot
* Click "Import"
* Navigate to the project folder
* Navigate to "godot/project.godot", click it, and click "Open > Import"

## Project History

For a long time, I've been an aspiring software engineer and a hobbyist game developer. I find the interlocking systems within complex software to be strangely beautiful, and games, aside from being fun, are enormously complex. Before the summer of 2026, I'd never had the opportunity to spend more than a few weeks working on a single personal project. In late May, I decided that this was the perfect chance to really dedicate myself to making something interesting.

In December 2025, I spent a week working on the mechanical foundations of an RPG. I wanted to see how much I could get done in a very limited amount of time; the RPG is possibly the most systems-heavy video game genre short of the Immersive Sim, so the project presented an interesting challenge. This summer, I decided to pick up where I left off. From the start of June, I spent another four weeks improving and adding mechanics, three weeks on art, and one week on final debugging and demonstration content. In total, approximately two months of work, prior to the initial public release.

Overall, I would say that my time spent working on this project has been extremely valuable for me. I've learned an enormous amount about project management and best practices for software development; having to stick with one program for an extended period of time teaches you a lot about why certain conventions exist and how they can be best utilized to your advantage. 

One of the most informative periods of development was actually the first week after I returned to my code; reassessing my work in the context of a long-term project rather than a short-term experiment, I discovered that most of it had to be rewritten. Specifically, I had serious issues with tight coupling. 

Rather than self-managing via a parent class, my menus were directly managed by a single script, which required an explicit reference to each menu. This made it unnecessarily difficult to add new menus, and significantly reduced the flexibility of my UI node structure. Similarly, there was no separation between inventory and inventory display; every item displayed by an item slot was actually stored within the script managing that slot, meaning it was impossible to easily display a single set of items in multiple different ways. 

The process of fixing these issues was extremely informative. In coming up with flexible, extensible solutions, I learned a lot about how to properly apply the tools and principles afforded by OOP. By reorganizing my menu system into a set of "functionality" classes parented to a single base class responsible for managing state, I was able to eliminate the need to register or directly manage my menus at all; and by splitting my item system into a "server" class and a "client" class linked by string ID, I opened up my item system to much more varied and flexible displays. These lessons served me well; as the project progressed, I managed to avoid any further infrastructural traffic jams.

This project was also an excellent opportunity to jump into a subject that I had essentially no experience with– that being 3D art. Those three weeks prior to the public release were essentially my first time using Blender. I devoted about half the time to modeling and half to texturing. As a final product, I produced a draft of the game's first area, modeled and textured in a low-poly / early-3D style. 

Rather than pull textures from online sources, or paint them digitally, I chose to procedurally generate them via custom shaders within Blender; I thought it would be an interesting challenge, and if successful, I would likely be able to produce good-looking textures at a much faster rate than I could by hand. Thankfully, I was correct on both counts. I was able to produce a number of reusable node groups which created interesting visual effects (speckles, splotches, grid lines, etc), and by chaining them and baking the result, I produced a broad variety of interesting materials– varnished hardwood, stucco, bathroom tiles, roof shingles, etc.

I intend to continue working on this project; I've very much enjoyed the development process so far, and I have creative ambitions for it that I want to pursue. The rate of progress will likely slow significantly as I enter my final semester of college and job applications become an active concern, but I'm passionate about this project, and I'm not planning on letting it go.

If you are a recruiter or other person considering me for employment, then thank you for reading to this point! I really appreciate that you've taken the time to look at my project, and I hope that it's demonstrated that I would be a productive and passionate member of your team. 

If you have any questions, ideas, proposals, or other thoughts, then please reach out to me using the information I provided in my application, or at [zaler0451@gmail.com](mailto:zaler0451@gmail.com)

Best,  
William Vargas
