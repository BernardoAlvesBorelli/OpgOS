#!/bin/bash

# Garante que todos os scripts tenham permissão de execução
chmod +x *.sh

echo "--- Iniciando processo de Build e Execução ---"

# Tenta compilar, gerar ISO e rodar o QEMU.
# Se qualquer um desses falhar, ele para a execução dessa cadeia,
# mas o ';' garante que o código pule para o context.sh logo em seguida.
(./build.sh && ./iso.sh && ./qemu.sh)

# Captura o status de saída da cadeia anterior (opcional, para log)
RETVAL=$?

echo -e "\n--- Gerando Contexto do Projeto ---"
./context.sh

if [ $RETVAL -eq 0 ]; then
    echo "Processo concluído com sucesso."
else
    echo "Ocorreu um erro durante o build/run (Erro: $RETVAL). Contexto atualizado para debug."
fi

exit $RETVAL