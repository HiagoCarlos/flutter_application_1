import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'job_provider.dart';

class LoginScreen extends StatelessWidget {
  final userCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blueAccent, Colors.blueGrey],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.work_outline, size: 60, color: Colors.blueAccent),
                    const SizedBox(height: 10),
                    const Text("DevJobs Hunter", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 30),
                    TextField(
                      controller: userCtrl,
                      decoration: const InputDecoration(labelText: "Usuário", prefixIcon: Icon(Icons.person), border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: "Senha", prefixIcon: Icon(Icons.lock), border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
                        child: const Text("ENTRAR"),
                        onPressed: () async {
                          bool ok = await Provider.of<JobProvider>(context, listen: false).login(userCtrl.text, passCtrl.text);
                          if (ok) {
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen()));
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Erro no login")));
                          }
                        },
                      ),
                    ),
                    TextButton(
                      child: const Text("Criar Conta"),
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RegisterScreen())),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatelessWidget {
  final userCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Criar Conta")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(controller: userCtrl, decoration: const InputDecoration(labelText: "Novo Usuário", border: OutlineInputBorder())),
            const SizedBox(height: 16),
            TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: "Nova Senha", border: OutlineInputBorder())),
            const SizedBox(height: 24),
            ElevatedButton(
              child: const Text("CADASTRAR"),
              onPressed: () {
                Provider.of<JobProvider>(context, listen: false).register(userCtrl.text, passCtrl.text);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Criado! Faça login.")));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class JobDetailScreen extends StatelessWidget {
  final Job job;
  const JobDetailScreen({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(job.company), backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(job.title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            const SizedBox(height: 20),
            Row(children: [const Icon(Icons.place, color: Colors.grey), const SizedBox(width: 10), Expanded(child: Text(job.location, style: const TextStyle(fontSize: 16)))]),
            const SizedBox(height: 10),
            Row(children: [const Icon(Icons.business, color: Colors.grey), const SizedBox(width: 10), Expanded(child: Text(job.company, style: const TextStyle(fontSize: 16)))]),
            const Divider(height: 40),
            const Text("Link para candidatura:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(5)),
              child: SelectableText(job.url, style: const TextStyle(color: Colors.blue)),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Link copiado para a área de transferência!")));
                },
                child: const Text("CANDIDATAR-SE AGORA"),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<JobProvider>(context, listen: false).getJobs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Vagas Disponíveis"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.star),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FavScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            onPressed: () {
              Provider.of<JobProvider>(context, listen: false).logout();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
            },
          )
        ],
      ),
      body: Consumer<JobProvider>(
        builder: (context, provider, child) {
          if (provider.loading) return const Center(child: CircularProgressIndicator());
          
          return ListView.builder(
            itemCount: provider.jobs.length,
            itemBuilder: (context, index) {
              var job = provider.jobs[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => JobDetailScreen(job: job)));
                  },
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue[100],
                    child: const Icon(Icons.code, color: Colors.blue),
                  ),
                  title: Text(job.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(job.company),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite_border, color: Colors.redAccent),
                    onPressed: () {
                      provider.saveFavorite(job);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Salvo nos favoritos!")));
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class FavScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Meus Favoritos")),
      body: Consumer<JobProvider>(
        builder: (context, provider, child) {
          if (provider.favorites.isEmpty) {
            return const Center(child: Text("Nenhuma vaga salva ainda."));
          }
          return ListView.builder(
            itemCount: provider.favorites.length,
            itemBuilder: (context, index) {
              var fav = provider.favorites[index];
              Job job = Job(title: fav['title'], company: fav['company'], url: fav['url'], location: fav['location']);
              
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => JobDetailScreen(job: job)));
                  },
                  leading: const Icon(Icons.star, color: Colors.amber),
                  title: Text(fav['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(fav['company']),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                ),
              );
            },
          );
        },
      ),
    );
  }
}