#!/bin/bash
set -euo pipefail
IFS=$'\n\t'

# Directories containing FASTA files
HIC_DIR="/data2/service_center_analyses/durum_wheat/k-mers_on_contigs/with_HiC"          # HiC assemblies (*.fa)
NON_HIC_DIR="/data2/service_center_analyses/durum_wheat/k-mers_on_contigs/without_HiC"  # nonHiC assemblies (*.fa)

# Output directories for Meryl databases
MERYL_DB_DIR="/data2/service_center_analyses/durum_wheat/k-mers_on_contigs/meryl_dbs"
mkdir -p "${MERYL_DB_DIR}/HiC"
mkdir -p "${MERYL_DB_DIR}/non_HiC"

# Temporary directory (for intersections)
TMP_DIR="/data2/service_center_analyses/durum_wheat/k-mers_on_contigs/tmp"
mkdir -p "${TMP_DIR}"

# Set k-mer length
K=31

echo "### Building Meryl databases for Hi‑C assemblies ###"
for fasta in "${HIC_DIR}"/*.fa; do
    base=$(basename "$fasta" .fa)
    echo "Processing Hi‑C assembly: $base"
    # Build a Meryl database; the database is stored as a directory
    srun -c 100 meryl count k=${K} memory=300 threads=100 output "${MERYL_DB_DIR}/HiC/${base}.meryl" "$fasta"
done

echo "### Building Meryl databases for non–Hi‑C assemblies ###"
for fasta in "${NON_HIC_DIR}"/*.fa; do
    base=$(basename "$fasta" .fa)
    echo "Processing non–Hi‑C assembly: $base"
    srun -c 100 meryl count k=${K} memory=300 threads=100 output "${MERYL_DB_DIR}/non_HiC/${base}.meryl" "$fasta"
done

# Create an output CSV file for the similarity matrix
matrix_file="shared_kmers_matrix_durum_wheat.csv"
echo "NonHiC,HiC,SharedKmers" > "${matrix_file}"

echo "### Comparing k-mer databases (non–Hi‑C vs Hi‑C) ###"
# Loop over each non-HiC Meryl database
for non_db in "${MERYL_DB_DIR}/non_HiC/"*.meryl; do
    non_prefix=$(basename "$non_db" .meryl)

    # Loop over each HiC Meryl database
    for hic_db in "${MERYL_DB_DIR}/HiC/"*.meryl; do
         hic_prefix=$(basename "$hic_db" .meryl)

         # Define a temporary intersection database path
         temp_int="${TMP_DIR}/tmp_int_${non_prefix}_${hic_prefix}.meryl"
         # Remove any previous temporary database if it exists
         rm -rf "$temp_int"

         echo "Running: meryl intersect output ${temp_int} ${non_db} ${hic_db}"
         # Compute the intersection of the two databases
         srun -c 100 meryl intersect memory=300 threads=100 output "$temp_int" "$non_db" "$hic_db"

         # Dump the intersection database and count the number of lines (each line is a unique k-mer)
         shared_count=$(meryl print memory=300 threads=100 "$temp_int" | wc -l)

         # Append the result (non-HiC assembly, HiC assembly, shared k-mer count) to the CSV file
         echo "${non_prefix},${hic_prefix},${shared_count}" >> "${matrix_file}"

         # Clean up the temporary intersection database
         rm -rf "$temp_int"
    done
done

echo "### Comparison complete. Results are in ${matrix_file} ###"
