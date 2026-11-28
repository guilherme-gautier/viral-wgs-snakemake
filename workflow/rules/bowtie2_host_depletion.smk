# Remoção das reads que apresentam alinhamento contra o genoma do hospedeiro
rule bowtie2_host_depletion:
    input:
        r1=str(PATHS['fastp_results']/"{sample}"/"{sample}_1.fastp.fastq.gz"),
        r2=str(PATHS['fastp_results']/"{sample}"/"{sample}_2.fastp.fastq.gz"),
    output:
        r1=str(PATHS['bowtie2_host_depletion_results']/"{sample}"/"{sample}_1.bowtie2_host_depletion.fastq.gz"),
        r2=str(PATHS['bowtie2_host_depletion_results']/"{sample}"/"{sample}_2.bowtie2_host_depletion.fastq.gz"),
    params:
        index=str(PATHS['host_reference_index']),
        alignment_mode=config['bowtie2_host_depletion']['alignment_mode'],
        max_alignments=config['bowtie2_host_depletion']['max_alignments'],
        include_flags=config['bowtie2_host_depletion']['include_flags'],
        exclude_flags=config['bowtie2_host_depletion']['exclude_flags'],
        sam=str(PATHS['bowtie2_host_depletion_results']/"{sample}"/"{sample}.sam"),
        bowtie2_threads=config['bowtie2_host_depletion']['bowtie2_threads'],
        samtools_threads=config['bowtie2_host_depletion']['samtools_threads'],
    threads:
        config['bowtie2_host_depletion']['max_threads'],
    resources:
        mem_mb=config['bowtie2_host_depletion']['mem_mb'],
    message:
        "Realizando depleção do hospedeiro da amostra {wildcards.sample}"
    log:
        stdout=str(PATHS['bowtie2_host_depletion_logs']/"{sample}"/"{sample}_bowtie2_host_depletion.stdout.log"),
        stderr=str(PATHS['bowtie2_host_depletion_logs']/"{sample}"/"{sample}_bowtie2_host_depletion.stderr.log"),
    benchmark:
        str(PATHS['bowtie2_host_depletion_benchmarks']/"{sample}"/"{sample}_bowtie2_host_depletion.tsv"),
    conda:
        "../envs/bowtie2.yaml"
    shell:
        # Alinhamento das reads contra o genoma de referência do hospedeiro
        "bowtie2 "
            "{params.alignment_mode} "
            "-k {params.max_alignments} "
            "--threads {params.bowtie2_threads} "
            "--mm "
            "-x {params.index:q} "
            "-1 {input.r1:q} "
            "-2 {input.r2:q} "
            "-S {params.sam:q} "
            "> {log.stdout:q} "
            "2> {log.stderr:q} && "
        
        # Identificação das operações do Samtools no arquivo de log
        "printf '\\n[ samtools collate | samtools fastq ]\\n' >> {log.stderr:q} && "

        # Agrupamento das reads R1 e R2 pelo nome
        "samtools collate "
            "-u "
            "-O "
            "{params.sam:q} "
            "2>> {log.stderr:q} | "

        # Recuperação dos pares não alinhados e conversão para arquivos FASTQ
        "samtools fastq "
            "-f {params.include_flags} "
            "-F {params.exclude_flags} "
            "-n "
            "-1 {output.r1:q} "
            "-2 {output.r2:q} "
            "-s /dev/null "
            "-0 /dev/null "
            "-@ {params.samtools_threads} "
            "- "
            "2>> {log.stderr:q} && "
        
        # Remoção do arquivo SAM após a recuperação das reads não alinhadas
        "rm {params.sam:q} "
