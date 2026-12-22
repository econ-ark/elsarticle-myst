---
title: MyST Markdown with the Elsevier CAS and elsarticle Classes
subtitle: Feature Reference and Template Examples
short_title: MyST and Elsevier Guide
description: A template demonstrating MyST Markdown integration with Elsevier's CAS and elsarticle journal classes.
date: 2026-01-08
authors:
  - id: alujan
    name: Alan E. Lujan
    email: alujan@jhu.edu
    url: https://econ-ark.org
    corresponding: true
    orcid: 0000-0002-5289-7054
    github: alanlujan91
    affiliations:
      - jhu-ksas
      - econ-ark
    roles:
      - Conceptualization
      - Methodology
      - Software
      - Writing - original draft
  - id: ccarroll
    name: Christopher D. Carroll
    email: ccarroll@jhu.edu
    url: https://econ.jhu.edu/people/ccarroll
    orcid: 0000-0003-3732-9312
    github: llorracc
    affiliations:
      - jhu-econ
      - econ-ark
    roles:
      - Supervision
      - Writing - review & editing
  - id: mnwhite
    name: Matthew N. White
    affiliations:
      - econ-ark
    roles:
      - Methodology
      - Software
affiliations:
  - id: jhu-ksas
    name: Johns Hopkins University
    department: Krieger School of Arts and Sciences
    city: Washington
    state: DC
    country: USA
    ror: https://ror.org/00za53h95
    url: https://krieger.jhu.edu
  - id: jhu-econ
    name: Johns Hopkins University
    department: Department of Economics
    city: Baltimore
    state: MD
    country: USA
    ror: https://ror.org/00za53h95
    url: https://econ.jhu.edu
  - id: econ-ark
    name: Econ-ARK
    url: https://econ-ark.org
tags:
  - D14
  - C61
  - G11
venue:
  title: Journal of Economic Dynamics and Control
keywords:
  - MyST Markdown
  - Elsevier
  - LaTeX
  - CAS Template
  - Scientific Publishing
  - Reproducible Research
license:
  content: CC-BY-4.0
  code: MIT
open_access: true
github: https://github.com/econ-ark/elsarticle-myst
abstract: |
  This article demonstrates MyST Markdown integration with Elsevier's CAS and elsarticle classes, covering typography, math, cross-references, admonitions, proofs, tables, figures, and code blocks.
keypoints:
  - MyST Markdown enables reproducible scientific writing
  - Seamless export to multiple journal formats
  - Rich mathematical and scientific notation support
summary: One Markdown source produces both Elsevier layouts and a website.
dedication: To everyone who has fought a LaTeX class file at midnight.
epigraph: |
  > Beware of bugs in the above code; I have only proved it correct, not tried it.
  >
  > -- Donald E. Knuth
funding:
  - statement: >-
      This research did not receive any specific grant from funding agencies
      in the public, commercial, or not-for-profit sectors.
math:
  '\R': '\mathbb{R}'
  '\N': '\mathbb{N}'
  '\E': '\mathbb{E}'
  '\Var': '\text{Var}'
  '\Cov': '\text{Cov}'
  '\argmax': '\operatorname{argmax}'
abbreviations:
  MyST: Markedly Structured Text
  CAS: Complex Article Service
  PDF: Portable Document Format
thumbnail: images/thumbnail.png
parts:
  declaration: >-
    The authors declare no competing interests. This template and this sample
    article were developed with the help of Claude Code.
  data_availability: No data were used for the research described in the article.
bibliography:
  - references.bib
downloads:
  - id: pdf-sc
    title: PDF (Single Column)
  - id: pdf-dc
    title: PDF (Double Column)
  - id: pdf-num
    title: PDF (Numbered References)
  - id: pdf-long
    title: PDF (Long Title)
exports:
  - id: pdf-sc
    format: pdf+tex
    template: ..
    output: exports/sample-sc.pdf
    columns: single
    graphical_abstract: images/sample-figure.png
  - id: pdf-dc
    format: pdf+tex
    template: ..
    output: exports/sample-dc.pdf
    columns: double
    graphical_abstract: images/sample-figure.png
  - id: pdf-num
    format: pdf+tex
    template: ..
    output: exports/sample-sc-numbers.pdf
    columns: single
    citation_style: numbers
    graphical_abstract: images/sample-figure.png
  - id: pdf-long
    format: pdf+tex
    template: ..
    output: exports/sample-long.pdf
    columns: single
    long_title: true
    graphical_abstract: images/sample-figure.png
  - id: pdf-els
    format: pdf+tex
    template: ..
    output: exports/sample-elsarticle.pdf
    document_class: elsarticle
    elsarticle_layout: preprint
    graphical_abstract: images/sample-figure.png
  # Second elsarticle export purely for branch coverage: the numeric
  # bibliography style, a production layout, review spacing and two columns
  # are otherwise never compiled by any export.
  - id: pdf-els-5p
    format: pdf+tex
    template: ..
    output: exports/sample-elsarticle-5p.pdf
    document_class: elsarticle
    elsarticle_layout: 5p
    citation_style: numbers
    columns: double
    review: true
    blind: double
    class_options: endfloat
    graphical_abstract: images/sample-figure.png
---

(sec-introduction)=
# Introduction

This document demonstrates {abbr}`MyST` Markdown {cite:p}`myst2024` with Elsevier's {abbr}`CAS` and elsarticle classes. The template renders to {abbr}`PDF` for camera-ready submission and to HTML for the project website.

Scientific publishing has traditionally relied on LaTeX {cite:p}`latex1994,pandocscholar2017`. MyST Markdown provides:

1. A familiar Markdown syntax based on CommonMark {cite:p}`markdown2004`
2. Equations, citations, and cross-references

Tools like Jupyter Notebooks {cite:p}`jupyter2016` enable literate programming.

:::{note}
:class: dropdown
:open: true
This article is both a feature reference and a test file: every feature should render in the web preview and in all six PDF exports, under CAS and elsarticle alike.
:::

# Typography Features

## Inline Formatting

Inline formatting includes **bold text**, *italic text*, `inline code`, {del}`strikethrough text`, and {u}`underlined text`.

Subscripts set H{sub}`2`O, and superscripts the 4{sup}`th` of July.

## Line Breaks

The world's shortest poem demonstrates line breaks:\
Fleas\
Adam\
Had 'em.

---Strickland Gillilan

## Quotations

A block quote, a pull quote, and an epigraph:

> We know what we are, but know not what we may be.
>
> --- William Shakespeare, Hamlet

:::{pull-quote}
One Markdown source produces both Elsevier layouts and a website.
:::

:::{epigraph}
The purpose of computing is insight, not numbers.

--- Richard W. Hamming, *Numerical Methods for Scientists and Engineers*
:::

## Definition Lists

CAS
: Complex Article Service, the Elsevier workflow the cas-sc and cas-dc classes target

## Footnotes

MyST supports footnotes[^fn1].

[^fn1]: Footnotes can contain **formatted text** and even `code`.

## Task Lists

Task lists render as bullet points in LaTeX:

- [x] Create template structure
- [ ] Submit to journal

# Mathematical Content

## Inline Mathematics

Inline math can use macros defined in the frontmatter: for $x \in \R$, we have $\Var(X) = \E[X^2] - (\E[X])^2$ and $\Cov(X, Y) = \E[XY] - \E[X]\,\E[Y]$.

## Display Equations

Maxwell's equations in differential form:

```{math}
:label: eq:maxwell

\begin{aligned}
\nabla \cdot \mathbf{E} &= \frac{\rho}{\varepsilon_0} \\
\nabla \cdot \mathbf{B} &= 0 \\
\nabla \times \mathbf{E} &= -\frac{\partial \mathbf{B}}{\partial t} \\
\nabla \times \mathbf{B} &= \mu_0 \mathbf{J} + \mu_0 \varepsilon_0 \frac{\partial \mathbf{E}}{\partial t}
\end{aligned}
```

The Bellman equation for dynamic programming, where the policy is the maximizing action $a^{\star}(s) = \argmax_a \{R(s,a) + \gamma \sum_{s'} P(s'|s,a) V(s')\}$:

$$
V(s) = \max_a \left\{ R(s, a) + \gamma \sum_{s'} P(s' | s, a) V(s') \right\}
$$ (eq:bellman)

Cross-references reach equations ({eq}`eq:maxwell`, {eq}`eq:bellman`) and sections ([Introduction](#sec-introduction)).

# Proofs and Theorems

:::{prf:definition} Convergent Sequence
:label: def-convergent

A sequence $(a_n)$ in $\R$ is said to be *convergent* if there exists a number $L \in \R$ such that for every $\varepsilon > 0$, there exists $N \in \N$ such that for all $n > N$:
$$
|a_n - L| < \varepsilon
$$
We write $\lim_{n \to \infty} a_n = L$.
:::

:::{prf:theorem} Squeeze Theorem
:label: thm-squeeze

Let $(a_n)$, $(b_n)$, and $(c_n)$ be sequences such that $a_n \leq b_n \leq c_n$ for all $n \geq N_0$. If
$$
\lim_{n \to \infty} a_n = \lim_{n \to \infty} c_n = L
$$
then $\lim_{n \to \infty} b_n = L$.
:::

:::{prf:proof}
:label: prf-squeeze
:nonumber:

*Proof of {prf:ref}`thm-squeeze`.*
Fix a number $\varepsilon > 0$. Since $a_n \to L$ and $c_n \to L$, there exist $N_1, N_2 \in \N$ such that:
- $|a_n - L| < \varepsilon$ for all $n > N_1$
- $|c_n - L| < \varepsilon$ for all $n > N_2$

Let $N = \max\{N_0, N_1, N_2\}$. For $n > N$, we have:
$$
L - \varepsilon < a_n \leq b_n \leq c_n < L + \varepsilon
$$
Thus $|b_n - L| < \varepsilon$, completing the proof.
:::

:::{prf:lemma} Triangle Inequality
:label: lem-triangle

For all $x, y \in \R$, we have $|x + y| \leq |x| + |y|$.
:::

:::{prf:corollary}
:label: cor-bounded

If $(b_n)$ is squeezed between two sequences converging to zero, then $b_n \to 0$.
:::

:::{prf:remark}
:label: rem-notation

{prf:ref}`thm-squeeze` uses the notion of convergence in {prf:ref}`def-convergent`.
:::

:::{prf:example} Convergent Sequence
:label: ex-convergent

The sequence $a_n = \frac{1}{n}$ converges to $0$. For any $\varepsilon > 0$, choose $N > \frac{1}{\varepsilon}$. Then for $n > N$:
$$
\left| \frac{1}{n} - 0 \right| = \frac{1}{n} < \frac{1}{N} < \varepsilon
$$
:::

# Admonitions

:::{warning}
Some MyST features render only in HTML output.
:::

:::{tip}
Suggestions for readers.
:::

:::{important}
Information that readers must not miss.
:::

:::{hint}
A pointer toward the solution.
:::

:::{caution}
Proceed carefully with large datasets.
:::

:::{attention}
The methodology differs from previous work.
:::

:::{danger}
Do not run this code in production without testing.
:::

:::{error}
This approach fails if the input matrix is singular.
:::

:::{seealso}
The [MyST documentation](https://mystmd.org/guide).
:::

# Code Blocks

```{code-block} python
:caption: Example Python implementation of the quadratic formula
:label: code-quadratic
:linenos:
:emphasize-lines: 9-10

import numpy as np
from typing import Tuple

def quadratic_formula(a: float, b: float, c: float) -> Tuple[float, float]:
    """Solve ax^2 + bx + c = 0 using the quadratic formula."""
    discriminant = b**2 - 4*a*c
    if discriminant < 0:
        raise ValueError("No real solutions")
    x1 = (-b + np.sqrt(discriminant)) / (2*a)
    x2 = (-b - np.sqrt(discriminant)) / (2*a)
    return x1, x2
```

As shown in {ref}`code-quadratic`, code can be captioned, numbered, and cross-referenced.

# Algorithms

For algorithm pseudocode, use raw LaTeX blocks with the `algorithm` and `algorithmic` environments:

```{raw} latex
\begin{algorithm}
\caption{Binary Search}\label{alg:binary-search}
\begin{algorithmic}[1]
\Require Sorted array $A[1..n]$, target value $x$
\Ensure Index $i$ such that $A[i] = x$, or $-1$ if not found
\State $\textit{low} \gets 1$
\State $\textit{high} \gets n$
\While{$\textit{low} \leq \textit{high}$}
    \State $\textit{mid} \gets \lfloor (\textit{low} + \textit{high}) / 2 \rfloor$
    \If{$A[\textit{mid}] = x$}
        \State \textbf{return} $\textit{mid}$
    \ElsIf{$A[\textit{mid}] < x$}
        \State $\textit{low} \gets \textit{mid} + 1$
    \Else
        \State $\textit{high} \gets \textit{mid} - 1$
    \EndIf
\EndWhile
\State \textbf{return} $-1$
\end{algorithmic}
\end{algorithm}
```

# Tables

## Markdown Tables

:::{table} Comparison of numerical methods
:label: tbl:methods

| Method | Accuracy | Speed | Memory |
|--------|----------|-------|--------|
| Baseline | 85.2% | Fast | Low |
| Proposed | **92.1%** | Medium | Medium |
:::

Results are summarized in {ref}`tbl:methods`.

## List Tables

{ref}`tbl:dataset` is a list table.

```{list-table} Dataset characteristics
:header-rows: 1
:label: tbl:dataset

* - Dataset
  - Training Samples
  - Test Samples
  - Features
  - Classes
* - MNIST
  - 60,000
  - 10,000
  - 784
  - 10
* - CIFAR-10
  - 50,000
  - 10,000
  - 3,072
  - 10
```

## CSV Tables

{ref}`tbl:csv` is read from comma-separated values.

```{csv-table} Experimental results
:header-rows: 1
:label: tbl:csv

Model,Accuracy,Precision,Recall,F1-Score
Logistic Regression,0.82,0.81,0.83,0.82
Transformer,0.97,0.96,0.97,0.97
```

## Raw LaTeX Tables

For complex tables, use raw LaTeX blocks. Both classes can use the `booktabs`, `multirow`, `makecell`, `array`, and `dcolumn` packages:

```{raw} latex
\begin{table}[h]
\centering
\caption{Table features: multi-column headers, aligned decimals, and stacked cells}
\label{tbl:complex}
\begin{tabular}{@{}l l c D{.}{.}{2.2} r @{}}
\toprule
\multicolumn{2}{c}{\textbf{Category}} & \multicolumn{3}{c}{\textbf{Measurements}} \\
\cmidrule(lr){1-2} \cmidrule(lr){3-5}
Type & \makecell{Description\\(details)} & Status & \multicolumn{1}{c}{Value} & Count \\
\midrule
\multirow{3}{*}{Group A} 
  & Item 1 & Yes & 12.34 & 100 \\
  & Item 2 & Yes & 5.67 & 250 \\
  & Item 3 & - & 89.01 & 50 \\
\bottomrule
\end{tabular}
\end{table}
```

# Figures and Images

```{figure} images/sample-figure.png
:name: fig-sample
:width: 80%
:align: center

A sample figure demonstrating image support in the template.
```

See {ref}`fig-sample`.

<!-- Appendices go in the body, never in a `parts:` entry: README.md, "Appendices". -->

```{raw} latex
\appendix
```

:::{include} appendix.md
:::

+++ {"part": "biography"}

:::{raw:latex}
\bio{}
Alan E. Lujan develops open-source computational tools for economics at Johns Hopkins University and Econ-ARK.
\endbio
\bio{}
Christopher D. Carroll is a professor of economics at Johns Hopkins University and leads the Econ-ARK initiative for reproducible heterogeneous-agent macroeconomics.
\endbio
:::

+++
