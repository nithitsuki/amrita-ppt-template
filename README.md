# Amrita PPT

Create simple static slides with Typst for Amrita University presentations.

This package allows the creation of slides using standard Typst headings. It is designed to be lightweight and easy to use.

![Title Slide](./thumbnail.png)

![pg4 pic](./screenshots/pg4.png)

> **Note:** This package is slightly inspired by, and based on [Slydst](https://github.com/glambrechts/slydst).

## Installation

To install this package locally, clone the repository into your local Typst package directory.

**Linux:**
```bash
git clone https://github.com/nithitsuki/amrita-ppt-template.git "${XDG_DATA_HOME:-$HOME/.local/share}/typst/packages/local/amrita-ppt/0.0.1"
```

**macOS:**
```bash
git clone https://github.com/nithitsuki/amrita-ppt-template.git ~/Library/Application/typst/packages/local/amrita-ppt/0.0.1
```

**Windows (powershell):**
```powershell
git clone https://github.com/nithitsuki/amrita-ppt-template.git "$env:APPDATA/typst/packages/local/amrita-ppt/0.0.1"
```

## Usage

To start, just use the following preamble.

```typst
#import "@local/amrita-ppt:0.0.1": *

#show: slides.with(
  title: "Presentation Title",
  subtitle: "Subtitle",
  date: "Date",
  authors: ("Author Name",),
)

= Section Title

== Slide Title

Your content goes here.
```

## Components

You can use predefined boxes for definitions and theorems:

```typst
#definition(title: "Term")[
  Definition content.
]
```
