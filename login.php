<?php
session_start();
require_once 'config.php';

$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $email    = trim($_POST['email']    ?? '');
    $password = trim($_POST['password'] ?? '');

    if ($email === '' || $password === '') {
        $error = 'Veuillez remplir tous les champs.';
    } else {
        $pdo  = getDB();
        $stmt = $pdo->prepare(
            "SELECT id, nom, prenom, mot_de_passe, classe_id
             FROM stagiaires
             WHERE email = :email AND actif = 1
             LIMIT 1"
        );
        $stmt->execute([':email' => $email]);
        $user = $stmt->fetch();

        if ($user && password_verify($password, $user['mot_de_passe'])) {
            // Get filiere + annee info
            $stmt2 = $pdo->prepare(
                "SELECT c.annee_etude, c.nom AS classe, f.nom AS filiere, f.id AS filiere_id
                 FROM classes c
                 JOIN filieres f ON f.id = c.filiere_id
                 WHERE c.id = :cid"
            );
            $stmt2->execute([':cid' => $user['classe_id']]);
            $classInfo = $stmt2->fetch();

            $_SESSION['stagiaire_id'] = $user['id'];
            $_SESSION['nom']          = $user['nom'];
            $_SESSION['prenom']       = $user['prenom'];
            $_SESSION['classe_id']    = $user['classe_id'];
            $_SESSION['annee_etude']  = $classInfo['annee_etude'];
            $_SESSION['classe']       = $classInfo['classe'];
            $_SESSION['filiere']      = $classInfo['filiere'];
            $_SESSION['filiere_id']   = $classInfo['filiere_id'];

            header('Location: dashboard.php');
            exit;
        } else {
            $error = 'Email ou mot de passe incorrect.';
        }
    }
}
?>
<?php
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    var_dump($_POST);
    die();
}
?>
<!DOCTYPE html>
<html lang="fr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Connexion — CMC Portal</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="login.css">
</head>

<body>
    <div class="login-wrapper">
        <div class="login-card">
            <div class="login-brand">
                <div class="brand-icon">
                    <i class="bi bi-mortarboard-fill"></i>
                </div>
                <h1>CMC Portal</h1>
                <p>Espace stagiaire — Consultez vos notes</p>
            </div>

            <?php if ($error): ?>
                <div class="alert-error">
                    <i class="bi bi-exclamation-circle-fill me-2"></i><?= htmlspecialchars($error) ?>
                </div>
            <?php endif; ?>

            <form method="POST" action="login.php" novalidate>
                <div class="field-group">
                    <label for="email">Adresse email</label>
                    <div class="input-wrap">
                        <i class="bi bi-envelope input-icon"></i>
                        <input
                            type="email"
                            id="email"
                            name="email"
                            placeholder="prenom.nom@cmc.ma"
                            value="<?= htmlspecialchars($_POST['email'] ?? '') ?>"
                            required
                            autocomplete="email">
                    </div>
                </div>

                <div class="field-group">
                    <label for="password">Mot de passe</label>
                    <div class="input-wrap">
                        <i class="bi bi-lock input-icon"></i>
                        <input
                            type="password"
                            id="password"
                            name="password"
                            placeholder="••••••••"
                            required
                            autocomplete="current-password">
                        <button type="button" class="toggle-pw" id="togglePw" tabindex="-1">
                            <i class="bi bi-eye" id="eyeIcon"></i>
                        </button>
                    </div>
                </div>

                <button type="submit" class="btn-login">
                    Se connecter <i class="bi bi-arrow-right ms-1"></i>
                </button>
            </form>

            <div class="login-footer">
                &copy; <?= date('Y') ?> CMC Portal — Tous droits réservés
            </div>
        </div>
    </div>

    <script>
        const togglePw = document.getElementById('togglePw');
        const pwInput = document.getElementById('password');
        const eyeIcon = document.getElementById('eyeIcon');
        togglePw.addEventListener('click', () => {
            const show = pwInput.type === 'password';
            pwInput.type = show ? 'text' : 'password';
            eyeIcon.classList.toggle('bi-eye', !show);
            eyeIcon.classList.toggle('bi-eye-slash', show);
        });
    </script>
</body>

</html>