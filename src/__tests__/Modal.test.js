import { render, screen } from "@testing-library/react";

import HireMeModal from "../components/HireMeModal";

test("modal shows the children and a close button", async () => {
  render(<HireMeModal />);

  expect(
    screen.getByText(/What project are you looking for?/i),
  ).toBeInTheDocument();

  const closeModal = screen.getByText(/Close/i);
  expect(closeModal).toBeInTheDocument();

  const closeModalButton = closeModal.parentElement;
  expect(closeModalButton).toBeInTheDocument();
});
