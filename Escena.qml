// Las mascotas en acción. Reparte lo que estás haciendo entre ellas.
import QtQuick

Item {
    id: escena

    property bool activa: true
    property bool globos: true
    property int punto: 5
    property real alturaPase: 85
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

    // Notas musicales que suben desde el DJ
    Repeater {
        id: notas

        model: 3

        Texto {
            text: "󰎇"
            font.pixelSize: escena.punto * 4
            color: [Comun.cPrimario, Comun.cTerciario, "#ffd166"][index]
            opacity: 0

            required property int index
        }
    }

    Rectangle {
        id: pelota

        property int turno: 0
        property real avance: 0

        visible: false
        width: escena.punto * 3
        height: width
        radius: width / 2
        color: "#ffd166"
        border.width: Math.max(2, escena.punto / 2)
        border.color: "#d9822b"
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

        lista.forEach((b, i) => {
            const fase = t + i * 1.3;
            const vuela = b.ia === "antigravity";
            let salto = vuela ? punto * (1.6 + 0.8 * Math.sin(fase * 2.2)) : 0;
            let giro = 0;
            let globo = "";

            // Lugar: solo pasean cuando no hay nada que hacer
            if (b.rol === "pasea" && !durmiendo) {
                if (Math.abs(b.x - b.destino) < 2 && Math.random() < dt / 2.5)
                    b.destino = Math.max(0, Math.min(width - b.width, b.lugar + (Math.random() - 0.5) * b.width));
            } else {
                b.destino = b.lugar;
            }
            const falta = b.destino - b.x;
            const anda = Math.abs(falta) >= 2;
            if (anda) {
                b.x += Math.sign(falta) * Math.min(Math.abs(falta), 70 * dt);
                b.izquierda = falta < 0;
            }

            b.parpadea = fase % 4.1 < 0.13;
            b.paso = anda ? Math.floor(t * 7) : vuela ? Math.floor(t * 5) : 0;
            b.cuadro = Math.floor(fase * (b.rol === "dj" ? 5 : 4));

            switch (b.accion) {
            case "baila":
                salto += punto * 1.8 * Math.abs(Math.sin(fase * Math.PI * 2));
                giro = 7 * Math.sin(fase * Math.PI * 2);
                b.paso = Math.floor(fase * 4);
                break;
            case "dj":
                giro = 4 * Math.sin(t * Math.PI * 2);
                break;
            case "laptop":
                salto += punto * 0.35 * Math.abs(Math.sin(fase * 9)); // teclea
                break;
            case "mando":
                giro = 6 * Math.sin(fase * 3.1) * Math.sin(fase * 1.3);
                break;
            case "charla":
                salto += Math.sin(fase * 1.7) > 0 ? punto * 0.5 * Math.abs(Math.sin(fase * 11)) : 0;
                break;
            case "duerme":
                globo = "z".repeat(1 + Math.floor(t + i) % 3);
                break;
            }

            // Frases sueltas, por turnos para que no hablen todas a la vez
            const dichos = frases[b.accion];
            const ciclo = Math.floor(t / 2.4);
            if (dichos && ciclo % lista.length === i && t % 2.4 < 1.8)
                globo = dichos[(ciclo * 7 + i) % dichos.length];

            // El estado real de la IA manda sobre todo lo demás
            if (b.estado === "espera") {
                globo = "¡te toca!";
                salto += punto * Math.abs(Math.sin(t * 4));
            } else if (b.fiesta >= 0) {
                if (t - b.fiesta < 5) {
                    globo = "¡listo!";
                    salto += punto * 3.5 * Math.abs(Math.sin(t * 5));
                } else {
                    b.fiesta = -1;
                }
            }
            b.salto = salto;
            b.giro = giro;
            b.globo = globos ? globo : "";
        });

        animarPelota(jugadores, dt);
        animarNotas(lista.find(b => b.rol === "dj"));
    }

    function animarPelota(jugadores, dt) {
        const n = jugadores.length;
        pelota.visible = n > 1 && jugadores.every(b => Math.abs(b.x - b.destino) < 2);
        if (!pelota.visible)
            return;
        const de = jugadores[pelota.turno % n];
        const a = jugadores[(pelota.turno + 1) % n];
        const p = pelota.avance;
        const centro = (de.width - pelota.width) / 2;
        pelota.x = de.x + (a.x - de.x) * p + centro;
        pelota.y = suelo - de.height - pelota.height - 4 * alturaPase * p * (1 - p);
        de.izquierda = a.x < de.x;
        a.izquierda = de.x < a.x;
        // Impulso al lanzar y salto al recibir
        if (p < 0.2)
            de.salto += punto * 2 * Math.sin(Math.PI * p / 0.2);
        if (p > 0.75)
            a.salto += punto * 2 * Math.sin(Math.PI * (p - 0.75) / 0.5);
        pelota.avance += dt / 1.1;
        if (pelota.avance >= 1) {
            pelota.avance = 0;
            pelota.turno = (pelota.turno + 1) % n;
        }
    }

    function animarNotas(dj) {
        for (let i = 0; i < notas.count; i++) {
            const nota = notas.itemAt(i);
            if (!dj) {
                nota.opacity = 0;
                continue;
            }
            const p = (t / 2.4 + i / 3) % 1;
            nota.x = dj.x + dj.width * (0.1 + 0.35 * i) + punto * 2 * Math.sin(p * 7 + i);
            nota.y = dj.y - punto * 2 - alturaPase * 0.8 * p;
            nota.opacity = Math.sin(Math.PI * p);
        }
    }
}
