# Constrói o banco de dados personalizado do SnpEff a partir do arquivo GenBank
rule snpeff_custom_database:
    input:
        genbank=str(PATHS['viral_reference_genbank']),
    output:
        config_file=str(PATHS['snpeff_custom_database']/"snpEff.config"),
        genes_gbk=str(PATHS['snpeff_custom_database']/config['snpeff']['genome_id']/"genes.gbk"),
        database=str(PATHS['snpeff_custom_database']/config['snpeff']['genome_id']/"snpEffectPredictor.bin"),
    params:
        data_dir=config['snpeff']['data_dir'],
        genome_id=config['snpeff']['genome_id'],
        genome_name=config['snpeff']['genome_name'],
    threads:
        config['snpeff']['threads'],
    resources:
        mem_mb=config['snpeff']['mem_mb'],
    message:
        "Construindo banco de dados personalizado do SnpEff para {params.genome_id}"
    log:
        stdout=str(PATHS['snpeff_custom_database_logs']/"snpeff_custom_database.stdout.log"),
        stderr=str(PATHS['snpeff_custom_database_logs']/"snpeff_custom_database.stderr.log"),
    benchmark:
        str(PATHS['snpeff_custom_database_benchmarks']/"snpeff_custom_database.tsv"),
    conda:
        "../envs/snpeff.yaml"
    shell:
        "cp -- {input.genbank:q} {output.genes_gbk:q} "
            "2> {log.stderr:q} && "
        
        "printf 'data.dir = %s\\n' {params.data_dir:q} "
            "> {output.config_file:q} "
            "2>> {log.stderr:q} && "
        
        "printf '%s.genome : %s\\n' {params.genome_id:q} {params.genome_name:q} "
            ">> {output.config_file:q} "
            "2>> {log.stderr:q} && "
        
        "snpEff build "
            "-c {output.config_file:q} "
            "-genbank "
            "-v "
            "{params.genome_id:q} "
            "> {log.stdout:q} "
            "2>> {log.stderr:q} "
