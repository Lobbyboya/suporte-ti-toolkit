<img src="assets/banner.svg" width="100%" alt="Suporte TI Toolkit: diagnóstico, SQL e base de conhecimento. O mensageiro Lobbyboy pisca e faz sinal de paz.">

# Suporte TI Toolkit

Scripts de diagnóstico, consultas SQL e guias para os chamados mais comuns de Suporte N1 / Help Desk.

## Qual é o chamado?

| O usuário diz | Comece por |
|---|---|
| "Minha internet caiu" | [Guia de rede](kb/001-sem-internet.md) |
| "Mando imprimir e não sai nada" | [Guia da impressora](kb/002-impressora-nao-imprime.md) |
| "Meu computador está lento" | [Guia de lentidão](kb/003-computador-lento.md) |
| "O produto não passa no caixa" | [Consultas SQL](sql/consultas.sql) |

## Scripts

Só leem informações da máquina, sem mudar nenhuma configuração.

**Windows: rede.** Testa placa, gateway, DNS e internet, e aponta a primeira etapa que falha.

```powershell
.\windows\diagnostico-rede.ps1
```

```text
[ OK  ] Placa de rede: Ethernet com IP 192.168.1.2
[ OK  ] Gateway: 192.168.1.1 responde
[ OK  ] DNS: www.microsoft.com resolve para 23.194.182.92
[ OK  ] Internet: conexao HTTPS com www.microsoft.com aberta

Resultado: rede funcionando nas quatro etapas.
```

**Windows: resumo da máquina.** Mostra sistema, tempo ligado, memória, discos e processos mais pesados. Com `-Salvar`, grava um arquivo para anexar ao chamado.

```powershell
.\windows\resumo-maquina.ps1 -Salvar C:\Temp\resumo.txt
```

**Linux.** Confere disco, memória, gateway, DNS e internet.

```bash
./linux/diagnostico.sh
```

## Consultas SQL

Cinco consultas de conferência para um ERP de varejo: cadastro incompleto, código de barras duplicado, estoque negativo, diferença no fechamento de caixa e resumo do dia por forma de pagamento.

O [banco de exemplo](sql/esquema.sql) é **fictício** e não reproduz nenhum sistema real. Para rodar tudo em memória, com Node.js 22.5 ou mais novo:

```bash
node sql/testar.js
```

## Como foi testado

- **PowerShell:** Windows 11, no Windows PowerShell 5.1 e no PowerShell 7.
- **Bash:** Omarchy (Arch Linux).
- **SQL:** SQLite em memória.

## Licença

[MIT](LICENSE)
