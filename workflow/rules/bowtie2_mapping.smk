# Mapeia as reads após a depleção do hospedeiro
rule bowtie2_mapping:
    input:
        r1=(PATHS['bowtie2_host_depletion_results']/"{sample}"/"{sample}_1.bowtie2_host_depletion.fastq.gz"),
        r2=(PATHS['bowtie2_host_depletion_results']/"{sample}"/"{sample}_2.bowtie2_host_depletion.fastq.gz"),
        index=expand(
            str(PATHS['viral_reference_index_prefix']) + ".{index}.bt2",
                index=[1, 2, 3, 4, 'rev.1', 'rev.2']
        ),
    output:
        bam=str(PATHS['bowtie2_mapping_results']/"{sample}"/"{sample}.bowtie2_mapping.sorted.bam"),
        bai=str(PATHS['bowtie2_mapping_results']/"{sample}"/"{sample}.bowtie2_mapping.sorted.bam.bai"),
    params:
        reference=str(PATHS['viral_reference_index_prefix']),
        sam=str(PATHS['bowtie2_mapping_results']/"{sample}"/"{sample}.sam"),
        alignment_mode=config['bowtie2_mapping']['alignment_mode'],
        bowtie2_threads=config['bowtie2_mapping']['bowtie2_threads'],
        samtools_threads=config['bowtie2_mapping']['samtools_threads'],
    threads:
        config['bowtie2_mapping']['max_threads'],
    resources:
        mem_mb=config['bowtie2_mapping']['mem_mb'],
    message:
        "Mapeando as reads da amostra {wildcards.sample} contra a referência viral"
    log:
        stdout=str(PATHS['bowtie2_mapping_logs']/"{sample}"/"{sample}_bowtie2_mapping.stdout.log"),
        stderr=str(PATHS['bowtie2_mapping_logs']/"{sample}"/"{sample}_bowtie2_mapping.stderr.log"),
    benchmark:
        str(PATHS['bowtie2_mapping_benchmarks']/"{sample}"/"{sample}_bowtie2_mapping.tsv"),
    conda:
        "../envs/bowtie2.yaml"
    shell:
        # Alinhamento das reads contra a referência viral
        "bowtie2 "
            "-x {params.reference:q} "
            "-1 {input.r1:q} "
            "-2 {input.r2:q} "
            "{params.alignment_mode} "
            "--threads {params.bowtie2_threads} "
            "-S {params.sam:q} "
            "> {log.stdout:q} "
            "2> {log.stderr:q} && "

        # Identificação das operações do Samtools no arquivo de log
        "printf '\\n[ samtools sort ]\\n' >> {log.stderr:q} && "

        # Ordenação do arquivo SAM e conversão para BAM
        "samtools sort "
            "-@ {params.samtools_threads} "
            "-o {output.bam:q} "
            "{params.sam:q} "
            "2>> {log.stderr:q} && "
        
        # Identificação da operação de indexação no arquivo de log
        "printf '\\n[ samtools index ]\\n' >> {log.stderr:q} && "

        # Indexação do arquivo BAM ordenado
        "samtools index "
            "-b "
            "-@ {params.samtools_threads} "
            "{output.bam:q} "
            "2>> {log.stderr:q} && "
        
        # Remoção do arquivo SAM intermediário após a conclusão das operações
        "rm {params.sam:q}"
