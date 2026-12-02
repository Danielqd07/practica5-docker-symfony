<?php

namespace App\Controller;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpFoundation\RequestStack;
use Symfony\Component\Routing\Attribute\Route;
final class CarritoController extends AbstractController
{
    #[Route('/carrito/anadir/{producto}', name: 'carrito_anadir')]
    public function anadir(string $producto, RequestStack $requestStack): Response
    {
        $session = $requestStack->getCurrentRequest()->getSession();

        $carrito = $session->get('carrito', []);

        $carrito[] = $producto;

        $session->set('carrito', $carrito);

        return $this->redirectToRoute('carrito_ver');
    }

    #[Route('/carrito', name: 'carrito_ver')]
    public function ver(RequestStack $requestStack): Response
    {
        $session = $requestStack->getCurrentRequest()->getSession();

        $carrito = $session->get('carrito', []);

        return $this->render('carrito/index.html.twig', [
            'carrito' => $carrito,
        ]);
    }
    #[Route('/carrito/vaciar', name: 'carrito_vaciar')]
    public function vaciar(RequestStack $requestStack): Response
    {
        $session = $requestStack->getCurrentRequest()->getSession();

        $session->remove('carrito');

        return $this->redirectToRoute('carrito_ver');
    }
}
