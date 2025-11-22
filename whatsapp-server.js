const wa = require('@open-wa/wa-automate');

// Servidor HTTP simples para API WhatsApp
const http = require('http');
const port = process.env.WHATSAPP_PORT || 8002;

let client = null;

// Criar servidor HTTP
const server = http.createServer(async (req, res) => {
    res.setHeader('Content-Type', 'application/json');

    if (req.url === '/health') {
        res.writeHead(200);
        res.end(JSON.stringify({ status: 'ok', connected: client !== null }));
        return;
    }

    if (req.url === '/status') {
        res.writeHead(200);
        res.end(JSON.stringify({
            status: 'running',
            connected: client !== null,
            port: port
        }));
        return;
    }

    res.writeHead(404);
    res.end(JSON.stringify({ error: 'Not found' }));
});

server.listen(port, '0.0.0.0', () => {
    console.log(`WhatsApp API listening on port ${port}`);
});

// Iniciar cliente WhatsApp
wa.create({
    sessionId: 'raspberrypi-session',
    multiDevice: true,
    authTimeout: 60,
    blockCrashLogs: true,
    disableSpins: true,
    headless: true,
    hostNotificationLang: 'PT_BR',
    logConsole: false,
    popup: false,
    qrTimeout: 0,
}).then(c => {
    client = c;
    console.log('✅ WhatsApp cliente conectado!');

    // Listener para mensagens
    client.onMessage(async message => {
        console.log('Nova mensagem:', message.body);

        // Aqui você pode integrar com Ollama
        if (message.body.startsWith('/ai ')) {
            const prompt = message.body.substring(4);
            await client.sendText(message.from, `Recebido: ${prompt}`);
        }
    });
}).catch(err => {
    console.error('Erro ao iniciar WhatsApp:', err);
});

// Graceful shutdown
process.on('SIGTERM', async () => {
    console.log('Encerrando WhatsApp API...');
    if (client) {
        await client.kill();
    }
    server.close();
    process.exit(0);
});
