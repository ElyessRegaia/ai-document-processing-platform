import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';

interface FaqItem {
  id: number;
  question: string;
  reponse: string;
}

@Component({
  selector: 'app-help',
  standalone: true,
  imports: [CommonModule, FormsModule],
  templateUrl: './help.component.html',
  styleUrls: ['./help.component.css']
})
export class HelpComponent {
  searchTerm = '';
  openedId: number | null = null;

  faqs: FaqItem[] = [
    {
      id: 1,
      question: 'Comment numériser un nouveau document ?',
      reponse: 'Allez dans "Importer des documents", sélectionnez le dossier employé concerné, puis chargez le fichier scanné (PDF, JPG, PNG). Le système lance automatiquement la reconnaissance OCR pour extraire le texte.'
    },
    {
      id: 2,
      question: 'Comment retrouver un document rapidement ?',
      reponse: 'Utilisez la recherche multicritère dans "Documents" : vous pouvez chercher par nom, matricule employé, type de document ou date. Le texte extrait par OCR est aussi indexé.'
    },
    {
      id: 3,
      question: 'Qui peut consulter mon dossier administratif ?',
      reponse: 'Seuls l\'équipe RH, la direction générale (accès restreint) et votre manager direct (accès partiel selon ses droits) peuvent consulter votre dossier. Chaque consultation est tracée dans les journaux d\'audit.'
    },
    {
      id: 4,
      question: 'Que faire si un document est mal classé ?',
      reponse: 'Ouvrez le document concerné et utilisez l\'option de reclassement pour le déplacer vers le bon dossier ou changer son type. Si vous n\'avez pas les droits nécessaires, contactez un administrateur RH.'
    },
    {
      id: 5,
      question: 'Mes données sont-elles sécurisées ?',
      reponse: 'Oui. L\'accès est protégé par authentification sécurisée, les droits sont gérés par profil utilisateur, et des sauvegardes automatiques sont effectuées régulièrement conformément à la politique de sécurité du projet.'
    },
    {
      id: 6,
      question: 'Combien de temps les documents sont-ils conservés ?',
      reponse: 'Les durées de conservation respectent les obligations légales d\'archivage en vigueur. Pour une durée précise selon le type de document, contactez le service RH.'
    },
    {
      id: 7,
      question: 'J\'ai un problème technique, que faire ?',
      reponse: 'Consultez d\'abord cette FAQ. Si le problème persiste, contactez le support technique via les coordonnées ci-dessous.'
    }
  ];

  get filteredFaqs(): FaqItem[] {
    const term = this.searchTerm.trim().toLowerCase();
    if (!term) return this.faqs;
    return this.faqs.filter(f =>
      f.question.toLowerCase().includes(term) || f.reponse.toLowerCase().includes(term)
    );
  }

  toggleOpen(id: number): void {
    this.openedId = this.openedId === id ? null : id;
  }
}
