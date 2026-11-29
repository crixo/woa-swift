---
name: woa-refactor-folder-structure.prompt
description: Refactor the folder structure of the WOA project to prioritize functionalities over architectural patterns.
---
# Objective
Refactor the project structure of `/src/WOA` to prioritize functionalities over architectural patterns.

Currently the structure follows the architecture strategy using Views, Model, ViewModels... folders approach. I want to invert the current strategy giving priority to functionalities instead of architectural patterns for folder naming and organization. Files name will still follow the current architectural pattern, but the folders should be named around functionalities: business first and then also technical functionality if apply.
As result each folder eg. `Consulto` will contains all the related file for that functionality/Entitity/tecnicality
Update files in `.github` such as `copiloto-instructions.md` and any other instructions files with an opinion on this matter to have future generation implementing the new strategy.
Update the documentation files in the `/docs` folder to reflect the new structure and provide guidance on how to navigate and work within the refactored project.

# Output
As part of the paln provide a list of the new folder structure and the files that will be contained in each folder. The output must be a tree structure. The new structure should be clear, logical, and easy to navigate for developers working on the project.

The files in `/src/WOA` itself should not be changed, only the instructions and documentation files should be updated to reflect the new structure. The new project structure will be replicated manually following the plan provided. 