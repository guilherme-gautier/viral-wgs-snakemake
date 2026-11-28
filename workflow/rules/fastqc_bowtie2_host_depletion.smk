# Controle de qualidade das reads após a depleção do hospedeiro
rule fastqc_bowtie2_host_depletion:
    input:
        r1=str(PATHS['bowtie2_host_depletion_results']/"{sample}"/"{sample}_1.bowtie2_host_depletion.fastq.gz"),
        r2=str(PATHS['bowtie2_host_depletion_results']/"{sample}"/"{sample}_2.bowtie2_host_depletion.fastq.gz"),
    output:
        r1=multiext(
            str(PATHS['fastqc_bowtie2_host_depletion_results']/"{sample}"/"{sample}_1.bowtie2_host_depletion_fastqc"), 
            ".html", ".zip"
        ),
        r2=multiext(
            str(PATHS['fastqc_bowtie2_host_depletion_results']/"{sample}"/"{sample}_2.bowtie2_host_depletion_fastqc"), 
            ".html", ".zip"
        ),
    params:
        outdir=str(PATHS['fastqc_bowtie2_host_depletion_results']/"{sample}"),
    threads:
        config['fastqc']['threads'],
    resources:
        mem_mb=config['fastqc']['mem_mb'],
    message:
        "FastQC das reads após a depleção do hospedeiro: amostra {wildcards.sample}"
    log:
        stdout=str(PATHS['fastqc_bowtie2_host_depletion_logs']/"{sample}"/"{sample}_fastqc_bowtie2_host_depletion.stdout.log"),
        stderr=str(PATHS['fastqc_bowtie2_host_depletion_logs']/"{sample}"/"{sample}_fastqc_bowtie2_host_depletion.stderr.log"),
    benchmark:
        str(PATHS['fastqc_bowtie2_host_depletion_benchmarks']/"{sample}"/"{sample}_fastqc_bowtie2_host_depletion.tsv"),
    conda:
        "../envs/fastqc.yaml"
    shell:
        "fastqc "
            "{input.r1:q} "
            "{input.r2:q} "
            "--outdir {params.outdir:q} "
            "--threads {threads} "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
