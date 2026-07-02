#### Como executar

1. Crie o ambiente virtual: python -m venv venv
2. Ative: .\venv\Scripts\Activate.ps1
3. Instale: pip install dbt-duckdb
4. Vá para a pasta: cd sensedia_project
5. Execute: dbt build (Isso rodará seeds, models e tests)


#### Perguntas escritas (responda no README, 4-8 linhas cada)

1. Por que você separou as camadas dessa forma?

    A "staging": Para limpeza e tipagem
    A "intermediate": regras de negócio
    A "marts": Fato e consumo
     
2. Onde você guardaria o flag is_post_mortem como BOOL e onde colocaria o rótulo
"Sim/Não"? Por quê?

    No projeto guardei na camada "intermediate" de regras de negócio (podendo também ficar na "staging"), para assim facilitar a perfomance. Para nomenclatura de Sim ou Não, deve ser criado, como foi, na camada de "marts", pois é um rótulo de consumo visual, para BI.


3. Chegou um ticket histórico que faltou numa carga antiga (data de criação antiga). Seu
modelo incremental não o pegou. Por que e como resolveria?

    Considerando o cenário da regra sendo utilizada no projeto "created_at", é verificado a partir da última, então, os ticket's antigo seriam excluídos nessa regra, não sendo inseridos.
    Para corrigir temos alguns caminhos, alterção da regra incrimental, podendo considerar a data de "update_at", esperando que a mesma seja atualizada na origem do dado quando criado. Outro caminho seria, carga retroativa considerando um range de datas e ainda sim, se couber necessário uma carga full novamente.    


4. Você precisa renomear uma coluna da fact_incidents que alimenta a view de BI. Como
faz sem quebrar o consumo?

    Mantendo o alias para o mesmo nome de saída inicial, não impactando na coleta dos BI.


5. O que você faria com mais tempo? Quais trade-offs assumiu?

    Alteraria as tratativas manuais implementadas via "CASE WHEN" por um seed, tornando a manutenação independente do código em caso de novos registros. Implementação também no modelo dimensional, separando as entidades como orgnização em dimensões reutilizáveis.
    Ainda na camada de testes, ampliaria as validações afim de facilitar a governança e impacto de novas mudanças.
    Considerando esse projeto em possível automatização, monitoramento de base via "freshness", algo como validação diária do recebimento das arquivosd.
    
    
### Outras melhorias

6. Tratar timezone no corte de data (ex.: turno/dia em fuso local).

    Poderíamos incluir essa tratativa na camada de staging, tratando explicitamente antes do corte diário definindo um fuso horário local, exemplo SP.

7. Ideia de CI (o que rodaria num PR).
    Uma automatização para validar as alterações antes do "merge", rodando por exemplo o dbt para verificar se não houve quebra.

8. Lidar com schema drift (uma coluna nova/ausente na origem).
    Podemos incluir mais cenários de testes por validação de colunas. Nos scripts, definir as colunas esperadas (nome ao inves de *) e/ou
    utilizando do "dbt Contracts" definindo o layout esperado.

