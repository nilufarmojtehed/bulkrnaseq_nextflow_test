// 18 modulo per fare featurecounts

process FEATURECOUNTS {

    container 'community.wave.seqera.io/library/subread:2.1.1--ab75f84c2fa06990'
    
    input:
    path bams
    path gtf
    val strandedness
    val feature_type
    val attribute

    output:
    path "counts.txt",         emit: counts
    path "counts.txt.summary", emit: summary
    path "count_matrix.tsv",   emit: matrix

    script:
    """
    featureCounts -T ${task.cpus} \\
      -s ${strandedness} -t ${feature_type} -g ${attribute} \\
      -a ${gtf} \\
      -o counts.txt \\
      ${bams}
      
    # matrice pulita: gene_id + una colonna per campione
    cut -f1,7- counts.txt | tail -n +2 > count_matrix.tsv

    # nomi dei campioni senza il suffisso del BAM
    sed -i '1s#_Aligned.sortedByCoord.out.bam##g' count_matrix.tsv
    """
}