# Adicionar qualidades de alinhamento de indels ao BAM para permitir sua identificação pelo LoFreq
rule lofreq_indelqual:
    input:
        bam=str(PATHS['bowtie2_mapping_results']/"{sample}"/"{sample}.bowtie2_mapping.sorted.bam"),
        reference=str(PATHS['viral_reference_fasta']),
        fai=str(PATHS['viral_reference_fai']),
    output:
        bam=str(PATHS['lofreq_variant_calling_results']/"indelqual"/"{sample}"/"{sample}.lofreq_indelqual.bam"),
        bai=str(PATHS['lofreq_variant_calling_results']/"indelqual"/"{sample}"/"{sample}.lofreq_indelqual.bam.bai"),
    params:
        mode=config['lofreq']['indelqual']['mode'],
    threads:
        config['lofreq']['indelqual']['threads'],
    resources:
        mem_mb=config['lofreq']['indelqual']['mem_mb'],
    message:
        "Adicionando qualidades de indels ao BAM da amostra {wildcards.sample}"
    log:
        stdout=str(PATHS['lofreq_variant_calling_logs']/"indelqual"/"{sample}"/"{sample}_lofreq_indelqual.stdout.log"),
        stderr=str(PATHS['lofreq_variant_calling_logs']/"indelqual"/"{sample}"/"{sample}_lofreq_indelqual.stderr.log"),
    benchmark:
        str(PATHS['lofreq_variant_calling_benchmarks']/"indelqual"/"{sample}"/"{sample}_lofreq_indelqual.tsv"),
    conda:
        "../envs/lofreq.yaml"
    shell:
        # Adiciona qualidades de indels utilizando o modelo Dindel
        "lofreq indelqual "
            "{params.mode} "
            "--ref {input.reference:q} "
            "-o {output.bam:q} "
            "{input.bam:q} "
            "> {log.stdout:q} "
            "2> {log.stderr:q} && "
        
        # Identificação da indexação do BAM no arquivo de log
        "printf '\\n[ samtools index ]\\n' >> {log.stderr:q} && "

        # Indexa o BAM preparado para utilização pelo call-parallel
        "samtools index "
            "{output.bam:q} "
            "{output.bai:q} "
            ">> {log.stdout:q} "
            "2>> {log.stderr:q} "


# Executa a chamada de SNVs e Indels com LoFreq sobre os alinhamentos pareados
rule lofreq_variant_calling:
    input:
        bam=str(PATHS['lofreq_variant_calling_results']/"indelqual"/"{sample}"/"{sample}.lofreq_indelqual.bam"),
        bai=str(PATHS['lofreq_variant_calling_results']/"indelqual"/"{sample}"/"{sample}.lofreq_indelqual.bam.bai"),
        reference=str(PATHS['viral_reference_fasta']),
        fai=str(PATHS['viral_reference_fai']),
    output:
        raw_vcf=temp(str(PATHS['lofreq_variant_calling_results']/"{sample}"/"{sample}.lofreq.raw.vcf.gz")),
        raw_tbi=temp(str(PATHS['lofreq_variant_calling_results']/"{sample}"/"{sample}.lofreq.raw.vcf.gz.tbi")),
        filtered_vcf=str(PATHS['lofreq_variant_calling_results']/"{sample}"/"{sample}.lofreq.vcf.gz"),
        filtered_tbi=str(PATHS['lofreq_variant_calling_results']/"{sample}"/"{sample}.lofreq.vcf.gz.tbi"),
    params:
        min_baseq=config['lofreq']['variant_calling']['min_baseq'],
        min_alt_baseq=config['lofreq']['variant_calling']['min_alt_baseq'],
        min_mapq=config['lofreq']['variant_calling']['min_mapq'],
        min_cov=config['lofreq']['variant_calling']['min_cov'],
        allele_freq=config['lofreq']['variant_calling']['allele_freq'],
    threads:
        config['lofreq']['variant_calling']['threads'],
    resources:
        mem_mb=config['lofreq']['variant_calling']['mem_mb'],
    log:
        stdout=str(PATHS['lofreq_variant_calling_logs']/"{sample}"/"{sample}_lofreq_variant_calling.stdout.log"),
        stderr=str(PATHS['lofreq_variant_calling_logs']/"{sample}"/"{sample}_lofreq_variant_calling.stderr.log"),
    benchmark:
        str(PATHS['lofreq_variant_calling_benchmarks']/"{sample}"/"{sample}_lofreq_variant_calling.tsv"),
    conda:
        "../envs/lofreq.yaml"
    shell:
        # Executa a chamada inicial de SNVs e Indels com LoFreq
        "lofreq call-parallel "
            "--pp-threads {threads} "
            "--min-bq {params.min_baseq} "
            "--min-alt-bq {params.min_alt_baseq} "
            "--min-mq {params.min_mapq} "
            "--call-indels "
            "-f {input.reference:q} "
            "-o {output.raw_vcf:q} "
            "{input.bam:q} "
            "> {log.stdout:q} "
            "2> {log.stderr:q} && "

        # Identificação da etapa adicional de filtragem nos arquivos de log
        "printf '\\n[ lofreq filter ]\\n' >> {log.stderr:q} && "

        # Aplica os filtros adicionais de cobertura e frequência alélica
        "lofreq filter "
            "--cov-min {params.min_cov} "
            "--af-min {params.allele_freq} "
            "-i {output.raw_vcf:q} "
            "-o {output.filtered_vcf:q} "
            ">> {log.stdout:q} "
            "2>> {log.stderr:q} "
