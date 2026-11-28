import 'package:flutter/material.dart';
import '../f/modelos.dart';
import '../f/repositorio_supabase.dart';
import '../f/servicio_auth.dart';
import '../widgets_maestro/boton_maestro.dart';
import '../widgets_maestro/encabezado_maestro.dart';
import '../widgets_maestro/estilos_maestro.dart';
import '../widgets_maestro/pagina_maestro.dart';
import 'asistencia_abrir.dart';

class PantallaGruposMaestro extends StatefulWidget {

  const PantallaGruposMaestro({super.key});

  @override
  State<PantallaGruposMaestro> createState() => _PantallaGruposMaestroState();
}

class _PantallaGruposMaestroState extends State<PantallaGruposMaestro> {

  List<Lista> _grupos = const [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarGrupos();
  }

  Future<void> _cargarGrupos() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    final maestroId = ServicioAuth().usuarioId;
    if (maestroId == null) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = 'No hay sesión activa.';
      });
      return;
    }

    try {
      final grupos = await RepositorioSupabase().obtenerListas(
        maestroId: maestroId,
      );

      if (!mounted) return;

      if (grupos.length == 1) {
        // Un solo grupo: entrar directamente sin mostrar la lista.
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => PantallaAsistenciaAbrir(
              grupo: grupos.first,
              conRegresar: false,
            ),
          ),
        );
        return;
      }

      setState(() {
        _grupos = grupos;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = 'No se pudieron cargar los grupos.';
      });
    }
  }

  void _seleccionarGrupo(Lista grupo) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PantallaAsistenciaAbrir(grupo: grupo),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return PaginaMaestro(
      conRegresar: false,

      children: [

        const EncabezadoMaestro(),

        const SizedBox(height: 20),

        Container(
          color: EstilosMaestro.verdeTitulo,
          padding: const EdgeInsets.all(5),

          child: const Text(
            'Grupos asignados',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.black,
            ),
          ),
        ),

        const SizedBox(height: 20),

        if (_cargando)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: EstilosMaestro.margenPagina,
            ),
            child: Column(
              children: [
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 12),
                BotonMaestro(
                  texto: 'Reintentar',
                  fondo: EstilosMaestro.azulGrupo,
                  onPressed: _cargarGrupos,
                ),
              ],
            ),
          )
        else if (_grupos.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: EstilosMaestro.margenPagina,
              vertical: 40,
            ),
            child: Text(
              'No tiene grupos asignados.',
              textAlign: TextAlign.center,
            ),
          )
        else
          for (final grupo in _grupos)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                EstilosMaestro.margenPagina,
                0,
                EstilosMaestro.margenPagina,
                10,
              ),

              child: FractionallySizedBox(
                widthFactor: 0.7,

                child: SizedBox(
                  width: double.infinity,

                  child: BotonMaestro(
                    texto: grupo.nombre,
                    fondo: EstilosMaestro.azulGrupo,
                    padding: const EdgeInsets.all(8),
                    onPressed: () => _seleccionarGrupo(grupo),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
