// Las mascotas en acción. Reparte lo que estás haciendo entre ellas.
import QtQuick

Item {
    id: escena

    property bool activa: true
    property bool globos: true
    property int punto: 4
    property real alturaPase: 80
    property real suelo: height
    readonly property var ias: ["claude", "codex", "antigravity"].filter(ia => Comun.mascotas[ia])
    readonly property string clave: Actividad.lista.join(",") + "|" + ias.map(ia => Comun.estadoDe(ia)).join(",")
    readonly property bool sinNada: Actividad.lista.length === 0

    property real t: 0 // segundos de animación
    property real cambio: 0 // momento del último cambio de actividad
    property real anterior: 0
    readonly property bool durmiendo: sinNada && t - cambio > 40

    onClaveChanged: repartir()
    onActivaChanged: anterior = 0
    Component.onCompleted: repartir()

    readonly property var solas: ({
            juego: "mando",
            discord: "charla",
            musica: "dj",
            codigo: "laptop"
        })
    readonly property var frases: ({
            laptop: ["</>", "{ }", "git push", "npm run", "; ;", "¡compila!"],
            charla: ["¡jaja!", "GG", "¿otra?", "¡vamos!", "XD", "óyeme"],
            mando: ["¡toma!", "+100", "¡uf!", "GG"]
        })

    function elegir(actos, n) {
        if (actos.length === 0)
            return Array(n).fill("pasea");
        if (actos.length === 1) {
            if (actos[0] === "juego")
                return Array(n).fill(n > 1 ? "pelota" : "mando");
            if (actos[0] === "musica")
                return n === 1 ? ["dj"] : Array(n).fill("baila").map((a, i) => i === Math.floor(n / 2) ? "dj" : a);
            return Array(n).fill(solas[actos[0]]);
        }
        // Dos actividades para tres: dos juegan juntas, o una baila con el DJ
        if (actos.length === 2 && n === 3) {
            const otra = actos.find(a => a !== "juego");
            if (actos[0] === "juego")
                return ["pelota", "pelota", solas[otra]];
            return [solas[actos[0]], solas[actos[1]], actos.includes("musica") ? "baila" : solas[actos[0]]];
        }
        return Array(n).fill("").map((_, i) => solas[actos[i % actos.length]]);
    }

    function repartir() {
        const roles = elegir(Actividad.lista, ias.length);
        // Si una IA está trabajando de verdad, que sea ella quien programe
        const i = roles.indexOf("laptop");
        const j = ias.findIndex(ia => Comun.estadoDe(ia) === "trabajando");
        if (i >= 0 && j >= 0 && roles[j] !== "laptop")
            [roles[i], roles[j]] = [roles[j], roles[i]];
        for (let k = 0; k < grupo.count; k++)
            if (grupo.itemAt(k))
                grupo.itemAt(k).rol = roles[k];
        cambio = t;
        pelota.avance = 0;
        pelota.turno = 0;
    }

    Repeater {
        id: grupo

        model: escena.ias
        onCountChanged: Qt.callLater(escena.repartir)

        Mascota {
            id: bicho

            required property string modelData
            required property int index
            readonly property real lugar: escena.ias.length < 2 ? (escena.width - width) / 2 : index * (escena.width - width) / (escena.ias.length - 1)
            readonly property string estado: Comun.estadoDe(modelData)
            property string rol: "pasea"
            property string estadoPrevio: ""
            property real fiesta: -1 // momento en que terminó su trabajo
            property real destino: lugar
            property real velocidad: 0
            property real proximo: 0 // próxima ocurrencia al pasear
            property string gesto: ""
            property var pose: ({})

            ia: modelData
            punto: escena.punto
            accion: rol === "pasea" ? (escena.durmiendo ? "duerme" : "") : rol
            audifonos: Actividad.lista.includes("musica") || rol === "charla"
            x: lugar
            y: escena.suelo - height
            onEstadoChanged: {
                if (estadoPrevio === "trabajando" && (estado === "libre" || estado === "cerrado"))
                    fiesta = escena.t;
                estadoPrevio = estado;
            }
        }
    }

    // Partículas que suben de cada mascota según lo que hace
    readonly property var simbolos: ({
            dj: ["󰎇", "󰎈", "󰎇"],
            baila: ["󰎇"],
            laptop: ["</>", "{ }", "();"],
            mando: ["+1", "★", "+5"],
            duerme: ["z", "Z", "z"]
        })

    Repeater {
        id: particulas

        model: escena.ias.length * 3

        Texto {
            required property int index

            opacity: 0
            font.bold: true
            style: Text.Outline
            styleColor: "#1b1722"
        }
    }

    Rectangle {
        id: pelota

        property int turno: 0
        property real avance: 0

        visible: false
        width: escena.punto * 4.5
        height: width
        radius: width / 2
        color: "#ffd166"
        border.width: Math.max(2, escena.punto / 2)
        border.color: "#1b1722"

        Rectangle {
            x: parent.width * 0.25
            y: parent.height * 0.22
            width: parent.width * 0.28
            height: width
            radius: width / 2
            color: "#fff3c4"
        }
    }

    // Fluida mientras hacen algo, casi detenida si duermen y más ligera si juegas
    Timer {
        running: escena.activa && escena.visible
        repeat: true
        interval: escena.durmiendo ? 500 : Comun.modo === "equilibrado" ? 16 : 33
        onTriggered: {
            const ahora = Date.now();
            const dt = escena.anterior ? Math.min(0.6, (ahora - escena.anterior) / 1000) : 0;
            escena.anterior = ahora;
            escena.t += dt;
            escena.animar(dt);
        }
    }

    function animar(dt) {
        const lista = [];
        for (let i = 0; i < grupo.count; i++)
            if (grupo.itemAt(i))
                lista.push(grupo.itemAt(i));
        const jugadores = lista.filter(b => b.rol === "pelota" && b.estado !== "espera");
        const hablante = Math.floor(t / 2.4) % Math.max(1, lista.length);

        lista.forEach((b, i) => {
            const fase = t + i * 1.3;
            const ritmo = t * Math.PI * 2; // 120 pulsos por minuto
            const vuela = b.ia === "antigravity";
            const pose = {
                salto: vuela ? punto * (2 + 0.9 * Math.sin(fase * 2.2)) : 0,
                giro: 0,
                aplaste: 0.012 * Math.sin(fase * 2.6), // respira
                izq: -0.35,
                der: -0.35,
                mirada: 0,
                ojos: "abierto",
                habla: false,
                globo: ""
            };

            pasear(b, i, dt, lista);
            const falta = b.destino - b.x;
            const meta = Math.abs(falta) < 1 ? 0 : Math.sign(falta) * Math.min(90, Math.abs(falta) * 4);
            b.velocidad += (meta - b.velocidad) * Math.min(1, dt * 8); // acelera y frena
            b.x += b.velocidad * dt;
            const anda = Math.abs(b.velocidad) > 6;
            b.pasos = anda ? t * 14 : -1;
            if (anda) {
                pose.mirada = Math.sign(b.velocidad);
                pose.giro = vuela ? b.velocidad * 0.12 : 2.5 * Math.sin(t * 14);
                pose.izq = 0.3 * Math.sin(t * 14);
                pose.der = -pose.izq;
            }

            const dichos = frases[b.accion];
            if (dichos && hablante === i && t % 2.4 < 1.7)
                pose.globo = dichos[(Math.floor(t / 2.4) * 7 + i) % dichos.length];
            actuar(b, i, pose, fase, ritmo, hablante === i);

            if (fase % 4.1 < 0.14 && pose.ojos === "abierto")
                pose.ojos = "cerrado";

            // El estado real de la IA manda sobre todo lo demás
            if (b.estado === "espera") {
                pose.globo = "¡te toca!";
                pose.der = 0.8 + 0.3 * Math.sin(t * 12);
                pose.salto += punto * 1.5 * Math.abs(Math.sin(t * 5));
            } else if (b.fiesta >= 0) {
                if (t - b.fiesta < 5) {
                    const brinco = Math.abs(Math.sin(t * 5));
                    pose.globo = "¡listo!";
                    pose.ojos = "feliz";
                    pose.salto += punto * 5 * brinco;
                    pose.aplaste += 0.12 * (1 - brinco) - 0.05 * brinco;
                    pose.izq = pose.der = 1;
                } else {
                    b.fiesta = -1;
                }
            }

            b.pose = pose;
            b.disco = t * 200 % 360;
            b.luces = t + i;
        });

        animarPelota(jugadores, dt);
        lista.forEach(aplicar);
        animarParticulas(lista);
    }

    // Sin nada que hacer: caminan, saludan, se estiran o miran alrededor
    function pasear(b, i, dt, lista) {
        if (b.rol !== "pasea" || durmiendo) {
            b.destino = b.lugar;
            b.gesto = "";
            return;
        }
        if (t < b.proximo)
            return;
        const suerte = Math.random();
        b.proximo = t + 2.5 + Math.random() * 3;
        b.gesto = suerte < 0.45 ? "" : suerte < 0.65 ? "saluda" : suerte < 0.85 ? "mira" : "brinca";
        if (b.gesto === "")
            b.destino = Math.max(0, Math.min(width - b.width, b.lugar + (Math.random() - 0.5) * b.width * 1.3));
    }

    function actuar(b, i, pose, fase, ritmo, enTurno) {
        switch (b.accion) {
        case "baila":
            {
                const brinco = Math.abs(Math.sin(ritmo / 2 + i));
                pose.salto += punto * 2.4 * brinco;
                pose.aplaste += 0.09 * (1 - brinco);
                pose.giro = 9 * Math.sin(ritmo / 2 + i);
                pose.izq = Math.sin(ritmo / 2 + i);
                pose.der = -pose.izq;
                pose.ojos = Math.floor(fase / 3) % 2 ? "feliz" : "abierto";
                break;
            }
        case "dj":
            pose.giro = 3 * Math.sin(ritmo / 2);
            pose.aplaste += 0.05 * Math.abs(Math.sin(ritmo / 2));
            pose.izq = -0.5 + 0.35 * Math.sin(ritmo);
            pose.der = Math.floor(t / 4) % 2 ? 0.9 + 0.2 * Math.sin(ritmo) : -0.5; // a veces alza la mano
            pose.mirada = Math.sin(t * 1.6);
            pose.ojos = Math.floor(t / 4) % 2 ? "feliz" : "abierto";
            break;
        case "laptop":
            pose.aplaste += 0.015 * Math.sin(fase * 18);
            pose.izq = -0.5 + 0.25 * Math.sin(fase * 18);
            pose.der = -0.5 - 0.25 * Math.sin(fase * 18);
            pose.mirada = 0.8 * Math.sin(fase * 1.4); // lee la pantalla
            break;
        case "mando":
            pose.giro = 7 * Math.sin(fase * 3.1) * Math.sin(fase * 1.3);
            pose.izq = -0.75;
            pose.der = -0.75;
            pose.mirada = 0.7 * Math.sin(fase * 2.3);
            pose.habla = pose.globo !== "";
            break;
        case "charla":
            if (enTurno) {
                pose.habla = Math.sin(t * 16) > 0;
                pose.der = 0.3 + 0.4 * Math.sin(t * 5);
                pose.salto += punto * 0.6 * Math.abs(Math.sin(t * 8));
            } else {
                // Voltea a ver a quien habla y se ríe
                const turno = Math.floor(t / 2.4) % Math.max(1, grupo.count);
                pose.mirada = Math.sign(turno - i);
                pose.ojos = t % 2.4 > 1.2 ? "feliz" : "abierto";
            }
            break;
        case "duerme":
            pose.ojos = "cerrado";
            pose.izq = pose.der = -0.8;
            pose.aplaste = 0.07 + 0.035 * Math.sin(fase * 1.5);
            break;
        }
        if (b.rol === "pasea" && !durmiendo) {
            if (b.gesto === "saluda") {
                pose.der = 0.8 + 0.35 * Math.sin(t * 11);
                pose.ojos = "feliz";
            } else if (b.gesto === "mira") {
                pose.mirada = Math.sin(t * 1.8);
            } else if (b.gesto === "brinca") {
                const brinco = Math.abs(Math.sin(t * 4));
                pose.salto += punto * 3 * brinco;
                pose.aplaste += 0.1 * (1 - brinco);
            }
        }
    }

    function aplicar(b) {
        const p = b.pose;
        b.salto = p.salto;
        b.giro = p.giro;
        b.aplaste = p.aplaste;
        b.brazoIzq = p.izq;
        b.brazoDer = p.der;
        b.mirada = p.mirada;
        b.ojos = p.ojos;
        b.habla = p.habla;
        b.globo = globos ? p.globo : "";
    }

    function animarPelota(jugadores, dt) {
        const n = jugadores.length;
        pelota.visible = n > 1 && jugadores.every(b => Math.abs(b.x - b.destino) < 2);
        if (!pelota.visible)
            return;
        const de = jugadores[pelota.turno % n];
        const a = jugadores[(pelota.turno + 1) % n];
        const p = pelota.avance;
        pelota.x = de.x + (a.x - de.x) * p + (de.width - pelota.width) / 2;
        pelota.y = suelo - de.height - pelota.height - punto * 3 - 4 * alturaPase * p * (1 - p);
        pelota.rotation = 360 * p * Math.sign(a.x - de.x);
        for (const b of jugadores)
            b.pose.mirada = Math.max(-1, Math.min(1, (pelota.x - b.x - b.width / 2) / (b.width * 0.6)));

        // Se agacha, lanza con impulso y recibe con los brazos arriba
        if (p < 0.22) {
            de.pose.salto += punto * 3 * Math.sin(Math.PI * p / 0.22);
            de.pose.aplaste -= 0.08 * Math.sin(Math.PI * p / 0.22);
            de.pose.izq = de.pose.der = 1;
        }
        if (p > 0.6) {
            const q = (p - 0.6) / 0.4;
            a.pose.izq = a.pose.der = -0.35 + 1.35 * q;
            a.pose.aplaste += 0.13 * Math.sin(Math.PI * q);
            a.pose.ojos = "feliz";
        }
        pelota.avance += dt / 1.15;
        if (pelota.avance >= 1) {
            pelota.avance = 0;
            pelota.turno = (pelota.turno + 1) % n;
        }
    }

    function animarParticulas(lista) {
        for (let k = 0; k < particulas.count; k++) {
            const s = particulas.itemAt(k);
            const b = lista[Math.floor(k / 3)];
            const j = k % 3;
            const juego = simbolos[b?.accion];
            if (!juego || j >= juego.length || b.globo !== "") {
                s.opacity = 0;
                continue;
            }
            const p = (t / (b.accion === "duerme" ? 4 : 2.6) + j / juego.length + k * 0.13) % 1;
            s.text = juego[j];
            s.font.pixelSize = punto * (b.accion === "duerme" ? 3 + 2 * p : b.accion.length === 2 || b.accion === "baila" ? 5 : 3.2);
            s.color = [Comun.colores[b.ia], "#ffd166", "#ffffff"][j];
            s.x = b.x + b.width * (0.15 + 0.35 * j) + punto * 2 * Math.sin(p * 7 + j);
            s.y = b.y - punto * 5 - alturaPase * 0.65 * p;
            s.opacity = Math.sin(Math.PI * p);
        }
    }
}
