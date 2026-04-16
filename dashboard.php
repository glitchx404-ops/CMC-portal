<?php
require_once 'config.php';
$session = requireLogin();
$pdo = getDB();

$stagiaireId = $session['stagiaire_id'];
$filiereId   = $session['filiere_id'];
$anneeEtude  = $session['annee_etude'];

// ── Get current school year ──────────────────────────────
$anneeRow = $pdo->query("SELECT id, libelle FROM annees_scolaires WHERE en_cours = 1 LIMIT 1")->fetch();
$anneeId  = $anneeRow['id'];
$anneeLib = $anneeRow['libelle'];

// ── Year selector from GET ───────────────────────────────
$selectedYear = isset($_GET['annee']) ? (int)$_GET['annee'] : $anneeEtude;
if ($selectedYear < 1 || $selectedYear > 2) $selectedYear = $anneeEtude;

// ── Get modules for this filiere + year ──────────────────
$stmtMat = $pdo->prepare(
    "SELECT id, nom, code FROM matieres
     WHERE filiere_id = :fid AND annee_etude = :annee
     ORDER BY id"
);
$stmtMat->execute([':fid' => $filiereId, ':annee' => $selectedYear]);
$matieres = $stmtMat->fetchAll();

// ── Get all eval types ───────────────────────────────────
$evalTypes = $pdo->query("SELECT id, code, libelle FROM type_evaluations ORDER BY id")->fetchAll();

// ── Get grades for this student + year ───────────────────
$stmtNotes = $pdo->prepare(
    "SELECT n.matiere_id, te.code AS eval_code, n.note
     FROM notes n
     JOIN type_evaluations te ON te.id = n.type_eval_id
     JOIN matieres m ON m.id = n.matiere_id
     WHERE n.stagiaire_id = :sid
       AND m.filiere_id   = :fid
       AND m.annee_etude  = :annee
       AND n.annee_scolaire_id = :asid"
);
$stmtNotes->execute([
    ':sid'  => $stagiaireId,
    ':fid'  => $filiereId,
    ':annee'=> $selectedYear,
    ':asid' => $anneeId,
]);
$rawNotes = $stmtNotes->fetchAll();

// Index notes by [matiere_id][eval_code]
$notesMap = [];
foreach ($rawNotes as $row) {
    $notesMap[$row['matiere_id']][$row['eval_code']] = $row['note'];
}

// ── Absences & retards summary ───────────────────────────
$absRow = $pdo->prepare(
    "SELECT COALESCE(SUM(heures),0) AS total_heures, COUNT(*) AS nb
     FROM absences WHERE stagiaire_id = :sid"
);
$absRow->execute([':sid' => $stagiaireId]);
$absData = $absRow->fetch();

$retRow = $pdo->prepare(
    "SELECT COUNT(*) AS nb FROM retards WHERE stagiaire_id = :sid"
);
$retRow->execute([':sid' => $stagiaireId]);
$retData = $retRow->fetch();

// ── Compute general average ──────────────────────────────
$allGrades = [];
foreach ($notesMap as $mId => $evals) {
    foreach ($evals as $note) {
        if ($note !== null) $allGrades[] = (float)$note;
    }
}
$moyenne = count($allGrades) ? round(array_sum($allGrades) / count($allGrades), 2) : null;

// Logout
if (isset($_GET['logout'])) {
    session_destroy();
    header('Location: login.php');
    exit;
}

// Determine which eval cols to show (hide empty columns)
$activeCols = [];
foreach ($evalTypes as $et) {
    foreach ($matieres as $mat) {
        if (isset($notesMap[$mat['id']][$et['code']])) {
            $activeCols[$et['code']] = $et['libelle'];
            break;
        }
    }
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Espace Stagiaire — CMC</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="style.css">
</head>
<body>

<!-- NAVBAR -->
<nav class="topbar">
    <div class="topbar-inner">
        <a class="topbar-brand" href="dashboard.php">
            <i class="bi bi-mortarboard-fill"></i> CMC Portal
        </a>
        <div class="topbar-right">
            <span class="user-info">
                <i class="bi bi-person-circle me-1"></i>
                <?= htmlspecialchars($session['prenom'] . ' ' . $session['nom']) ?>
                <span class="badge-filiere"><?= htmlspecialchars($session['filiere']) ?></span>
            </span>
            <a href="?logout=1" class="btn-logout">
                <i class="bi bi-box-arrow-right me-1"></i> Déconnexion
            </a>
        </div>
    </div>
</nav>

<div class="page-wrap">

    <!-- PAGE HEADER -->
    <div class="page-header">
        <div>
            <h1>Tableau de bord</h1>
            <p>Année scolaire <?= $anneeLib ?> &nbsp;·&nbsp; <?= htmlspecialchars($session['classe']) ?></p>
        </div>
        <!-- Year switcher -->
        <div class="year-tabs">
            <a href="?annee=1" class="year-tab <?= $selectedYear === 1 ? 'active' : '' ?>">1ère année</a>
            <a href="?annee=2" class="year-tab <?= $selectedYear === 2 ? 'active' : '' ?>">2ème année</a>
        </div>
    </div>

    <!-- STAT CARDS -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="stat-icon icon-blue"><i class="bi bi-star-fill"></i></div>
            <div class="stat-body">
                <span class="stat-label">Moyenne générale</span>
                <span class="stat-value"><?= $moyenne !== null ? $moyenne . '/20' : '—' ?></span>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon icon-amber"><i class="bi bi-clock-history"></i></div>
            <div class="stat-body">
                <span class="stat-label">Retards</span>
                <span class="stat-value"><?= $retData['nb'] ?></span>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon icon-red"><i class="bi bi-calendar-x"></i></div>
            <div class="stat-body">
                <span class="stat-label">Heures d'absence</span>
                <span class="stat-value"><?= $absData['total_heures'] ?>h</span>
            </div>
        </div>
        <div class="stat-card">
            <div class="stat-icon icon-green"><i class="bi bi-journal-text"></i></div>
            <div class="stat-body">
                <span class="stat-label">Modules</span>
                <span class="stat-value"><?= count($matieres) ?></span>
            </div>
        </div>
    </div>

    <!-- GRADES TABLE -->
    <div class="table-card">
        <div class="table-card-header">
            <h2>Notes — <?= $selectedYear === 1 ? '1ère' : '2ème' ?> année</h2>
            <span class="pill"><?= htmlspecialchars($session['filiere']) ?></span>
        </div>

        <?php if (empty($matieres)): ?>
        <div class="empty-state">
            <i class="bi bi-inbox"></i>
            <p>Aucune matière disponible pour cette année.</p>
        </div>
        <?php else: ?>
        <div class="table-responsive">
            <table class="grades-table">
                <thead>
                    <tr>
                        <th class="col-module">Module</th>
                        <?php foreach ($activeCols as $code => $label): ?>
                            <th><?= htmlspecialchars($label) ?></th>
                        <?php endforeach; ?>
                        <th>Moyenne</th>
                        <th>Statut</th>
                    </tr>
                </thead>
                <tbody>
                <?php foreach ($matieres as $mat):
                    $grades = [];
                    foreach ($activeCols as $code => $label) {
                        $grades[$code] = $notesMap[$mat['id']][$code] ?? null;
                    }
                    $vals = array_filter($grades, fn($v) => $v !== null);
                    $avg  = count($vals) ? round(array_sum($vals) / count($vals), 2) : null;
                    $hasEfm = isset($grades['EFM']) && $grades['EFM'] !== null;
                    $status = $avg === null ? 'pending' : ($avg >= 10 ? 'valide' : 'echec');
                ?>
                <tr>
                    <td class="col-module"><strong><?= htmlspecialchars($mat['nom']) ?></strong></td>
                    <?php foreach ($activeCols as $code => $label):
                        $g = $grades[$code] ?? null;
                    ?>
                    <td>
                        <?php if ($g !== null): ?>
                            <span class="grade <?= $g >= 12 ? 'grade-good' : ($g >= 10 ? 'grade-mid' : 'grade-bad') ?>">
                                <?= number_format($g, 2) ?>
                            </span>
                        <?php else: ?>
                            <span class="grade-empty">—</span>
                        <?php endif; ?>
                    </td>
                    <?php endforeach; ?>
                    <td>
                        <?php if ($avg !== null): ?>
                            <strong class="avg-value <?= $avg >= 12 ? 'avg-good' : ($avg >= 10 ? 'avg-mid' : 'avg-bad') ?>">
                                <?= number_format($avg, 2) ?>
                            </strong>
                        <?php else: ?>
                            <span class="grade-empty">—</span>
                        <?php endif; ?>
                    </td>
                    <td>
                        <?php if ($status === 'valide'): ?>
                            <span class="status status-ok"><i class="bi bi-check-circle-fill me-1"></i>Validé</span>
                        <?php elseif ($status === 'echec'): ?>
                            <span class="status status-fail"><i class="bi bi-x-circle-fill me-1"></i>Échec</span>
                        <?php else: ?>
                            <span class="status status-pending"><i class="bi bi-hourglass-split me-1"></i>En cours</span>
                        <?php endif; ?>
                    </td>
                </tr>
                <?php endforeach; ?>
                </tbody>
                <tfoot>
                    <tr>
                        <td class="col-module"><strong>Moyenne générale</strong></td>
                        <?php foreach ($activeCols as $code => $label):
                            $col = array_map(fn($mat) => $notesMap[$mat['id']][$code] ?? null, $matieres);
                            $col = array_filter($col, fn($v) => $v !== null);
                            $colAvg = count($col) ? round(array_sum($col) / count($col), 2) : null;
                        ?>
                        <td><?= $colAvg !== null ? '<strong>' . number_format($colAvg, 2) . '</strong>' : '—' ?></td>
                        <?php endforeach; ?>
                        <td colspan="2">
                            <strong class="avg-value <?= ($moyenne ?? 0) >= 12 ? 'avg-good' : (($moyenne ?? 0) >= 10 ? 'avg-mid' : 'avg-bad') ?>">
                                <?= $moyenne !== null ? number_format($moyenne, 2) . ' / 20' : '—' ?>
                            </strong>
                        </td>
                    </tr>
                </tfoot>
            </table>
        </div>
        <?php endif; ?>
    </div>

</div><!-- /page-wrap -->

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
