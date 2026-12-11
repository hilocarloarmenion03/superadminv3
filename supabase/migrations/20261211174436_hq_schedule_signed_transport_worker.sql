select cron.schedule('loxada-hq-v3-merch-signed-transport','* * * * *','call loxada_link.run_peer_worker()');;
