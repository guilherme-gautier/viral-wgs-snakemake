# Trimagem, filtragem e controle de qualidade das reads brutas
rule fastp_raw:
    input:
        r1=str(PATHS['raw_reads']/"{sample}"/"{sample}_1.fastq.gz"),
        r2=str(PATHS['raw_reads']/"{sample}"/"{sample}_2.fastq.gz"),
    output:
        r1=str(PATHS['fastp_results']/"{sample}"/"{sample}_1.fastp.fastq.gz"),
        r2=str(PATHS['fastp_results']/"{sample}"/"{sample}_2.fastp.fastq.gz"),
        unpaired1=str(PATHS['fastp_results']/"{sample}"/"{sample}_1.unpaired.fastp.fastq.gz"),
        unpaired2=str(PATHS['fastp_results']/"{sample}"/"{sample}_2.unpaired.fastp.fastq.gz"),
        html=str(PATHS['fastp_results']/"{sample}/{sample}.fastp.html"),
        json=str(PATHS['fastp_results']/"{sample}/{sample}.fastp.json"),
    params:
        trim_front1=config['fastp']['trim_front1'],
        trim_front2=config['fastp']['trim_front2'],
        cut_window_size=config['fastp']['cut_window_size'],
        cut_mean_quality=config['fastp']['cut_mean_quality'],
        qualified_quality_phred=config['fastp']['qualified_quality_phred'],
        unqualified_percent_limit=config['fastp']['unqualified_percent_limit'],
        n_base_limit=config['fastp']['n_base_limit'],
        complexity_threshold=config['fastp']['complexity_threshold'],
        length_required=config['fastp']['length_required'],
        detect_adapter_for_pe=("--detect_adapter_for_pe" if config['fastp']['detect_adapter_for_pe'] else ""),
        correction=("--correction" if config['fastp']['correction'] else ""),
        trim_poly_g=("--trim_poly_g" if config['fastp']['trim_poly_g'] else ""),
        trim_poly_x=("--trim_poly_x" if config['fastp']['trim_poly_x'] else ""),
        cut_tail=("--cut_tail" if config['fastp']['cut_tail'] else ""),
        low_complexity_filter=("--low_complexity_filter" if config['fastp']['low_complexity_filter'] else ""),
    threads:
        config['fastp']['threads'],
    resources:
        mem_mb=config['fastp']['mem_mb'],
    message:
        "Processando reads com Fastp: amostra {wildcards.sample}."
    log:
        stdout=str(PATHS['fastp_logs']/"{sample}"/"{sample}_fastp.stdout.log"),
        stderr=str(PATHS['fastp_logs']/"{sample}"/"{sample}_fastp.stderr.log"),
    benchmark:
        str(PATHS['fastp_benchmarks']/"{sample}"/"{sample}_fastp.tsv"),
    conda:
        "../envs/fastp.yaml"
    shell:
        "fastp "
            "--in1 {input.r1:q} "
            "--in2 {input.r2:q} "
            "--out1 {output.r1:q} "
            "--out2 {output.r2:q} "
            "--unpaired1 {output.unpaired1:q} "
            "--unpaired2 {output.unpaired2:q} "
            "--trim_front1 {params.trim_front1} "
            "--trim_front2 {params.trim_front2} "
            "{params.detect_adapter_for_pe} "
            "{params.correction} "
            "{params.trim_poly_g} "
            "{params.trim_poly_x} "
            "{params.cut_tail} "
            "--cut_window_size {params.cut_window_size} "
            "--cut_mean_quality {params.cut_mean_quality} "
            "--qualified_quality_phred {params.qualified_quality_phred} "
            "--unqualified_percent_limit {params.unqualified_percent_limit} "
            "--n_base_limit {params.n_base_limit} "
            "{params.low_complexity_filter} "
            "--complexity_threshold {params.complexity_threshold} "
            "--length_required {params.length_required} "
            "--thread {threads} "
            "--html {output.html:q} "
            "--json {output.json:q} "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
