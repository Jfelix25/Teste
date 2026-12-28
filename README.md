# Navalha & Cedro — barbearia

Site responsivo com catálogo de serviços, cadastro e login por e-mail, escolha de dia e horário, reserva, consulta e cancelamento de agendamentos.

## Ativar autenticação e agendamentos

1. O SQL de schema.sql já foi aplicado ao projeto Supabase conectado.
2. A URL e a chave publishable desse projeto já estão configuradas no index.html. Nunca use uma chave service_role no navegador.
3. Se quiser confirmar e-mail no cadastro, configure isso em Authentication → Providers → Email no Supabase.
4. Sirva a pasta por HTTP (por exemplo, npx serve .) e abra o endereço local gerado. O cliente Supabase é carregado como módulo; não abra o arquivo diretamente com file://.

As políticas RLS deixam cada cliente consultar e cancelar os próprios horários. Um índice único impede duas reservas ativas no mesmo horário. A consulta de disponibilidade expõe somente os horários ocupados, sem dados de clientes.

## Personalizar

Edite o nome, endereço, preços e horário no index.html. Ao alterar os dias ou horas de atendimento, atualize também as restrições em schema.sql e as opções de horário no script ao final do arquivo.

