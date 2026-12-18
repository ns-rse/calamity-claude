@default:
    @just --list

# docker compose up
dc_up:
    docker compose up -d

# docker compose up -d --force-recreate
dc_recreate:
    docker compose up -d --force-recreate

# docker compose logs arch -f
dc_log:
    docker compose logs arch -f

# docker compose exec arch passwd root
dc_root:
    docker compose exec arch passwd root

# docker compose down
dc_down:
    docker compose down arch

# ssh -p 2222 dev@localhost
ssh:
    source .env
    ssh -p ${SSH_PORT} dev@localhost
