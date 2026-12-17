// 13 process per fare qc dei file bam con samtools

process SAMTOOLS_QC {
    tag "$sample"

    container 'community.wave.seqera.io/library/samtools:1.17--eabfdf346ad29829'

    input:
    tuple val(sample), path(bam)

    output:
    path "${bam}.bai",             emit: bai
    path "${sample}.flagstat.txt", emit: flagstat
    path "${sample}.stats.txt",    emit: stats
    path "${sample}.idxstats.txt", emit: idxstats
    path "${bam}.md5",             emit: md5

    script:
    """
    samtools index ${bam}
    samtools flagstat ${bam} > ${sample}.flagstat.txt
    samtools stats    ${bam} > ${sample}.stats.txt
    samtools idxstats ${bam} > ${sample}.idxstats.txt
    md5sum ${bam} > ${bam}.md5
    """
}