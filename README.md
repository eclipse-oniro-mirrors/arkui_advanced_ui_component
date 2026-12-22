# advanced_ui_component

## Introduction
advanced_ui is an ArkTS-based UI framework that offers efficient UI combinations for applications in different use cases, bolstered by closed, consistent, and out-of-the-box public component APIs.

## Software Architecture
**Figure 1** Relationship between advanced_ui and ArkUI

![](figures/advanced_ui_en.png "Relationship between advanced_ui and ArkUI")

**Figure 2** advanced_ui architecture

![](figures/advanced_ui_sub_en.png "advanced_ui architecture")

## Directory Structure
The following figure shows the directory structure.

```
arkui_advanced_ui_component
├── atomicservicetabs                   # AtomicServiceTabs component
│   ├── source                          # Component implementation (.ets)
│   ├── interfaces                      # APIs (.js/.cpp/BUILD.gn)
│   └── atomicservicetabs.md            # Component usage guide
├── atomicservicenavigation             # AtomicServiceNavigation component
│   ├── source                          # Component implementation (.ets)
│   ├── interfaces                      # APIs (.js/.cpp/BUILD.gn)
│   └── atomicservicenavigation.md      # Component usage guide
├── atomicservicesearch                 # AtomicServiceSearch component
│   ├── source                          # Component implementation (.ets)
│   ├── interfaces                      # APIs (.js/.cpp/BUILD.gn)
│   └── atomicservicesearch.md          # Component usage guide
├── atomicserviceweb                    # AtomicServiceWeb component
│   ├── source                          # Component implementation (.ets)
│   ├── interfaces                      # APIs (.js/.cpp/BUILD.gn)
│   └── atomicserviceweb.md             # Component usage guide
├── customappbar                        # CustomAppBar component
│   ├── source                          # Component implementation (.ets)
│   ├── interfaces                      # APIs (.js/.cpp/BUILD.gn)
│   ├── atomicservicemenubar            # AtomicServiceMenuBar sub-component
│   └── customappbar.md                 # Component usage guide
├── fullscreenlaunchcomponent           # FullScreenLaunchComponent component
│   ├── source                          # Component implementation (.ets)
│   ├── interfaces                      # APIs (.js/.cpp/BUILD.gn)
│   └── fullscreenlaunchcomponent.md    # Component usage guide
├── halfscreenlaunchcomponent           # HalfScreenLaunchComponent component
│   ├── source                          # Component implementation (.ets)
│   ├── interfaces                      # APIs (.js/.cpp/BUILD.gn)
│   └── halfscreenlaunchcomponent.md    # Component usage guide
├── innerfullscreenlaunchcomponent      # InnerFullScreenLaunchComponent component
│   ├── source                          # Component implementation (.ets)
│   ├── interfaces                      # APIs (.js/.cpp/BUILD.gn)
│   └── innerfullscreenlaunchcomponent.md # Component usage guide
├── interstitialdialogaction            # InterstitialDialogAction component
│   ├── source                          # Component implementation (.ets)
│   ├── interfaces                      # APIs (.js/.cpp/BUILD.gn)
│   └── interstitialdialogaction.md     # Component usage guide
├── advanced_ui_component_static        # Static integration of advanced components
├── figures                             # Figures used in documents
└── patches                             # Patch files

```

## Component List

| Component | Description |
| --------- | ----------- |
| AtomicServiceTabs | Tabs component for atomic services |
| AtomicServiceNavigation | Navigation framework for atomic services |
| AtomicServiceSearch | Search bar for atomic services |
| AtomicServiceWeb | Web container for atomic services |
| CustomAppBar | Custom app bar (menu bar) for atomic services |
| FullScreenLaunchComponent | Full-screen atomic service launch (available to third-party apps) |
| HalfScreenLaunchComponent | Half-screen atomic service launch |
| InnerFullScreenLaunchComponent | In-app full-screen atomic service launch (system API, system apps only) |
| InterstitialDialogAction | Interstitial dialog |
| advanced_ui_component_static | Static library integration of advanced UI components |

## When to Use
With advanced_ui, you can develop your application UI must faster, leveraging its diverse array of UI component combinations with consistent design and style definitions. You can use and reuse any component anywhere as needed.

## Usage
For the usage of each component, see the .md file with the same name in the component directory (for example, customappbar/customappbar.md). For static library integration, see advanced_ui_component_static/advanced_ui_component_static.md.

## Evolution
The three launch components (FullScreenLaunchComponent, HalfScreenLaunchComponent, and InnerFullScreenLaunchComponent) are the main evolution directions of this repository.
