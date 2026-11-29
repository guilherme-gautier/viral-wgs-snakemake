# Constrói o índice Bowtie2 da referência do genoma viral
rule bowtie2_index:
    input:
        reference=str(PATHS['viral_reference_fasta']),
    output:
        index_files=multiext(
            str(PATHS['viral_reference_index_prefix']), 
            ".1.bt2", ".2.bt2", ".3.bt2", ".4.bt2", 
            ".rev.1.bt2", ".rev.2.bt2"
        ),
    params:
        index_prefix=str(PATHS['viral_reference_index_prefix']),
    threads:
        config['bowtie2_index']['threads'],
    resources:
        mem_mb=config['bowtie2_index']['mem_mb'],
    message:
        "Construindo o índice Bowtie2 da referência viral"
    log:
        stdout=str(PATHS['bowtie2_index_logs']/"bowtie2_index.stdout.log"),
        stderr=str(PATHS['bowtie2_index_logs']/"bowtie2_index.stderr.log"),
    benchmark:
        str(PATHS['bowtie2_index_benchmarks']/"bowtie2_index.tsv"),
    conda:
        "../envs/bowtie2.yaml"
    shell:
        "bowtie2-build "
            "--threads {threads} "
            "{input.reference:q} "
            "{params.index_prefix:q} "
            "> {log.stdout:q} "
            "2> {log.stderr:q} "
