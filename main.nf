
// 4 includo il primo modulo 
include {FASTP} from "./modules/fastp.nf"
// 8 includo il secondo modulo
include { STAR_ALIGN } from './modules/star_align.nf'
// 14 includo il terzo modulo
include { SAMTOOLS_QC } from './modules/samtools.nf'
// 19 includo il quarto modulo
include { FEATURECOUNTS } from './modules/featurecounts.nf'



params {
	// 1 input di fastp
	reads: String = '/home/tigem/n.mojtehed/data_training/fastqs/*_R1_001.fastq.gz'//path per i fastq 
	suffix: String = '_R1_001.fastq.gz'

	// 9 input di STAR_ALIGN
	star_index: Path = '/home/tigem/n.mojtehed/data_training/star_index' //path per l'indice STAR

	// 20 input di FEATURECOUNTS
    gtf: String = '/home/tigem/n.mojtehed/data_training/alignment/reference/Homo_sapiens.GRCh38.114.gtf'
    strandedness: Integer = 1
    feature_type: String = 'exon'
    attribute: String    = 'gene_id'

}

workflow {

	main:
	// 2 creo il channel
	channel_della_read = channel.fromPath(params.reads)
	.map{f-> tuple(f.name - params.suffix, f)}
	//map applica la trasformazione ad ogni elemento del channel singolarmente, in questo caso trasformo in tupla file, filepath

	// 5 chiamo il primo modulo
	FASTP(channel_della_read)

	// 10 chiamo il secondo modulo
	STAR_ALIGN(FASTP.out.reads, file(params.star_index)) // input sono i reads puliti da fastp e l'indice STAR

	// 15 chiamo il terzo modulo
	SAMTOOLS_QC(STAR_ALIGN.out.bam)

    // prima definisco bam_files
    bam_files = STAR_ALIGN.out.bam.map { sample, bam -> bam }

	// 21 chiamo il quarto modulo e uso bam_files
    FEATURECOUNTS(
        bam_files.collect(),
        file(params.gtf),
        params.strandedness,
        params.feature_type,
        params.attribute
    )



	// 6 scegli cosa vuoi pubblicare (viene salvata una copia fuori dalla cartella work e puoi conservarlo)
	publish:

	fastp_file = FASTP.out.reads.map { sample, f -> f } //in questo modo tiene solo il nome del file
	fastp_html = FASTP.out.html
	fastp_json = FASTP.out.json

	// 11 scegli cosa vuoi pubblicare (viene salvata una copia fuori dalla cartella work e puoi conservarlo)
    star_bam   = STAR_ALIGN.out.bam.map { sample, f -> f }
    star_log   = STAR_ALIGN.out.log_final
    star_sj    = STAR_ALIGN.out.sj
    star_genes = STAR_ALIGN.out.gene_counts

	// 16 pubblica samtools qc
	samtools_bai      = SAMTOOLS_QC.out.bai
	samtools_flagstat = SAMTOOLS_QC.out.flagstat
	samtools_stats    = SAMTOOLS_QC.out.stats
	samtools_idxstats = SAMTOOLS_QC.out.idxstats
	samtools_md5      = SAMTOOLS_QC.out.md5

	// 22 pubblica featurecounts
	counts   = FEATURECOUNTS.out.counts
	counts_summary  = FEATURECOUNTS.out.summary
	counts_matrix   = FEATURECOUNTS.out.matrix




}
 
// 7 scegli dove andranno i file n.b. nome in publish e output devono concidere
 output {
	
 	fastp_file		{ path 'fastp' }
    fastp_html      { path 'fastp' }
    fastp_json      { path 'fastp' }

// 12 scegli dove andranno i file STAR
    star_bam   { path 'star' }
    star_log   { path 'star/logs' }
    star_sj    { path 'star/logs' }
    star_genes { path 'star/genecounts' }

// 17 scegli dove andranno i file samtools qc
	samtools_bai      { path 'samtools_qc' }
	samtools_flagstat { path 'samtools_qc' }
	samtools_stats    { path 'samtools_qc' }
	samtools_idxstats { path 'samtools_qc' }
	samtools_md5      { path 'samtools_qc' }

// 23 scegli dove andranno i file featurecounts
	counts   { path 'featurecounts' }
	counts_summary  { path 'featurecounts' }
	counts_matrix   { path 'featurecounts' }
}
