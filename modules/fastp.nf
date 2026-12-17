// 3 creo il process

process FASTP {
	tag "$sample" //praticamente questa è un etichetta che nextflow associa ad ogni task, in questo caso gli associa il nome del sample
	
	// container 'incolla link container' se usi docker/singularity
	container 'community.wave.seqera.io/library/fastp:1.4.0--8808d8f6dbcbc281'
	input: 
	tuple val(sample), path(reads)

	output:
	tuple val(sample), path("${sample}_clean_R1_001.fastq.gz"), emit: reads //sarebbe FASTP.out[0] assegno nome reads per comodità
	path "${sample}_fastp_report.html", emit: html //deve coincidere con il nome che gli do in publish
	path "${sample}_fastp_report.json", emit: json
	
	script:

	"""
    fastp -i ${reads} -o ${sample}_clean_R1_001.fastq.gz \\
      --trim_poly_x \\
      --cut_tail --cut_tail_window_size 1 --cut_tail_mean_quality 10 \\
      -l 20 -Q -w ${task.cpus} \\
      -h ${sample}_fastp_report.html \\
      -j ${sample}_fastp_report.json

    """
}
