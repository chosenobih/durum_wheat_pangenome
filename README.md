# Durum Wheat Pangenome k-mer Similarity Analysis

## Overview

This repository contains the k-mer–based similarity analysis script used to match **non-HiC durum wheat genome assemblies** to the most similar **HiC-anchored reference genotypes**.

The primary goal of this analysis is to **identify the closest HiC-based genotype** for each non-HiC assembly, enabling scaffolding decisions to reduce reference bias, downstream comparative genomics, and pangenome integration.

Similarity is quantified using **shared k-mer counts** computed from polished contig assemblies.

---

## Summary of Analysis

- **Input**: Polished contig assemblies (FASTA) from multiple durum wheat genotypes  
- **Approach**: k-mer extraction and comparison  
- **k-mer length**: 21 (validated against higher k values)  
- **Tool used**: `meryl` v1.3  
- **Output**: Pairwise shared k-mer matrix and best-match genotype assignments  


---

## Rationale for k-mer–based matching

k-mer–based similarity provides a **reference-free, alignment-independent** method to quantify genomic relatedness. This is particularly useful when:

- Assemblies differ in contiguity (HiC vs non-HiC)
- Structural variation is expected
- Whole-genome alignments are computationally expensive

---

## k-mer Length Selection

Initial benchmarking was performed using multiple k-mer sizes, including **k = 21 and k = 64**.

Although higher k-mer sizes reduced absolute shared k-mer counts, the **identity of the best-matching genotype remained consistent across k values**. Based on this robustness and improved computational efficiency, **k = 21** was selected for all downstream analyses.

---

## Methods

### 1. k-mer extraction

k-mers were extracted from **polished contig assemblies** for each genotype using `meryl`.

Example command:

### 2. Pairwise k-mer comparison

For each non-HiC genotype, shared k-mers were computed against all HiC-anchored genotypes.

### 3. Shared k-mer matrix construction

- Rows represent non-HiC genotypes

- Columns represent HiC genotypes

- Values represent the number of shared 21-mers

### 4. Best-match genotype assignment

For each non-HiC genotype:

- The HiC genotype with the highest number of shared k-mers was assigned as the best match

- This assignment reflects overall genomic similarity based on k-mer content

### 5. Interpretation Notes

- Shared k-mer counts reflect overall sequence similarity, not local synteny

- Results are robust to k-mer size choice (validated with higher k values)

- Differences in assembly size and repeat content may affect absolute counts, but relative rankings remain informative
