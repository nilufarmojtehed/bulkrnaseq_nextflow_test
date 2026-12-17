// 7 aggiungo il secondo modulo

process STAR_ALIGN {
    tag "$sample"

    container 'community.wave.seqera.io/library/star:2.7.11b--5300af0cf0d14492'

    input:
    tuple val(sample), path(reads)
    path star_index // p.s. indice deve essere costruito con la stessa versione di STAR che userai per l'allineamento

    output:
    tuple val(sample), path("${sample}_Aligned.sortedByCoord.out.bam"), emit: bam
    path "${sample}_Log.final.out",        emit: log_final
    path "${sample}_SJ.out.tab",           emit: sj
    path "${sample}_ReadsPerGene.out.tab", emit: gene_counts
    path "${sample}_Unmapped.out.mate1",  emit: unmapped, optional: true

    script:
    """
    STAR --runThreadN ${task.cpus} \\
         --genomeDir ${star_index} \\
         --readFilesIn ${reads} --readFilesCommand zcat \\
         --outSAMtype BAM SortedByCoordinate \\
         --quantMode GeneCounts \\
         --outFilterMultimapNmax 20 \\
         --outFilterType BySJout \\
         --outFilterMismatchNoverLmax 0.1 \\
         --alignSJoverhangMin 8 --alignSJDBoverhangMin 1 \\
         --alignIntronMin 20 --alignIntronMax 1000000 \\
         --clip3pAdapterSeq AAAAAAAA \\
         --outSAMattributes NH HI NM MD \\
         --outSAMattrRGline ID:${sample} SM:${sample} PL:ILLUMINA \\
         --outReadsUnmapped Fastx \\
         --outFileNamePrefix ${sample}_
    """
}